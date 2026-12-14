# lib/sqa/lab/paper.rb
# frozen_string_literal: true

require 'json'
require 'time'
require 'fileutils'

module SQA
  module Lab
    # Paper trading with the safety rails a real desk would want. Nothing here
    # talks to a broker: fills are simulated at the price you supply.
    #
    #   Audit        -- append-only JSON-lines record of every order attempt
    #   Guard        -- a kill switch whose EXISTENCE on disk is authoritative
    #   PaperAccount -- an average-cost ledger that obeys the guard
    #
    # The asymmetry is deliberate: anything (a script, an LLM agent) may STOP
    # trading by tripping the guard, but resuming requires a named human.
    module Paper
      # Raised when the guard blocks an order. Nothing was booked.
      class Halted < Error; end

      # Raised when an order would spend money the account does not have.
      class Rejected < Error; end

      # Append-only audit log: one JSON object per line, flushed to disk.
      # Recording never raises -- a failed log line must not mask the real error.
      class Audit
        attr_reader :path

        def initialize(path)
          @path = path
        end

        # @return [Hash] the entry that was (or could not be) written
        def record(event, **fields)
          entry = { ts: Time.now.utc.iso8601(3), event: event.to_s, **fields }
          FileUtils.mkdir_p(File.dirname(path))
          File.open(path, 'a') do |file|
            file.puts(JSON.generate(entry))
            file.fsync
          end
          entry
        rescue SystemCallError, JSON::GeneratorError
          entry
        end

        # @return [Array<Hash>] every entry, oldest first
        def entries
          return [] unless File.exist?(path)

          File.readlines(path, chomp: true).reject(&:empty?).map { |line| JSON.parse(line, symbolize_names: true) }
        end
      end

      # Global kill switch. The HALT file's existence is what counts; its JSON
      # body is attribution only, so a truncated or corrupt file still halts.
      class Guard
        HALT_FILE = 'HALT'

        attr_reader :directory, :audit

        # @param directory [String] where the HALT file lives
        # @param audit [Audit] defaults to audit.jsonl in `directory`
        def initialize(directory, audit: Audit.new(File.join(directory, 'audit.jsonl')))
          @directory = directory
          @audit     = audit
          @tripped   = false
        end

        def halt_path = File.join(directory, HALT_FILE)

        # In-memory flag first: a full disk must not be able to un-halt us.
        def halted? = @tripped || File.exist?(halt_path)

        # Stop all trading. Always allowed, for anyone.
        def trip(reason:, source: 'unknown')
          @tripped = true
          FileUtils.mkdir_p(directory)
          File.write(halt_path, JSON.generate(ts: Time.now.utc.iso8601, reason: reason, source: source))
          audit.record(:halt_tripped, reason: reason, source: source)
          self
        rescue SystemCallError
          self
        end

        # Resume trading. A human decision: it must be attributed to a person.
        # @raise [SQA::Lab::Error] when `confirmed_by` is blank
        def clear(confirmed_by:)
          raise Error, 'guard: resuming requires confirmed_by: <a person\'s name>' if confirmed_by.to_s.strip.empty?

          FileUtils.rm_f(halt_path)
          @tripped = false
          audit.record(:halt_cleared, confirmed_by: confirmed_by.to_s)
          self
        end

        # @return [Hash, nil] who halted and why, when that can be read
        def reason
          JSON.parse(File.read(halt_path), symbolize_names: true)
        rescue SystemCallError, JSON::ParserError
          nil
        end
      end

      # One order as booked: positive quantity buys, negative sells.
      Ticket = Data.define(:symbol, :quantity, :price, :client_order_id) do
        def buy? = quantity.positive?
        def notional = quantity * price
        def bookable? = !quantity.zero? && price.positive?

        # Why a long-only cash account (no margin, no shorting) holding `cash`
        # and `held` shares must refuse this order, if it must.
        # @return [String, nil]
        def refusal(cash, held, cost)
          if buy?
            'insufficient cash for this order' if notional + cost > cash + 1e-9
          elsif -quantity > held + 1e-9
            'cannot sell more than is held (long-only account)'
          end
        end

        # The position row after this fill given what was held at what
        # average cost; nil when the position is closed out. A buy
        # re-averages the cost, a sell keeps it.
        def position_after(held, basis)
          total = held + quantity
          return nil if total.abs < 1e-9

          { quantity: total, cost: buy? ? ((held * basis) + notional) / total : basis }
        end

        # Realized P&L of the part that was sold, against the average cost.
        def realized(basis) = quantity.negative? ? -quantity * (price - basis) : 0.0
      end

      # A simulated brokerage account: cash plus average-cost positions,
      # persisted atomically as JSON. Every order passes the Guard and is
      # written to the Audit log whether it fills or not.
      class Account
        DEFAULT_CASH   = 100_000.0
        MIN_ORDER      = 10.0 # dollars: smaller differences are not worth trading
        DRIFT_BAND     = 0.05 # fraction of a target a position may drift before it is rebalanced
        EMPTY_POSITION = { quantity: 0.0, cost: 0.0 }.freeze

        Fill = Data.define(:id, :symbol, :quantity, :price, :fee, :realized, :client_order_id, :ts)

        attr_reader :directory, :guard, :audit, :fee

        def initialize(directory, initial_cash: DEFAULT_CASH, fee: nil)
          @directory = directory
          @audit     = Audit.new(File.join(directory, 'audit.jsonl'))
          @guard     = Guard.new(directory, audit: @audit)
          @fee       = Costs.resolve(fee)
          @ledger    = load_ledger(initial_cash.to_f)
        end

        def ledger_path = File.join(directory, 'paper_ledger.json')
        def cash        = @ledger[:cash]
        def fills       = @ledger[:fills]

        # @return [Hash{String => Hash}] { symbol => { quantity:, cost: } } (cost = average price)
        def positions = @ledger[:positions]

        def quantity(symbol) = positions.dig(symbol.to_s, :quantity) || 0.0

        # Cash plus positions marked at `prices` (a missing price uses the average cost).
        def equity(prices = {})
          cash + positions.sum { |symbol, row| row[:quantity] * (prices[symbol] || prices[symbol.to_sym] || row[:cost]) }
        end

        # Buy (positive) or sell (negative) `quantity` at `price`.
        #
        # A repeated `client_order_id` returns the earlier fill instead of
        # trading twice, so a retry after a crash is safe.
        #
        # @raise [Halted] when the guard is tripped
        # @raise [Rejected] when the order would overdraw the account
        # @return [Fill]
        def order(symbol, quantity, price:, client_order_id: nil)
          symbol = symbol.to_s
          repeat = client_order_id && fills.find { |fill| fill[:client_order_id] == client_order_id }
          return Fill.new(**repeat) if repeat

          audit.record(:order_attempt, symbol: symbol, quantity: quantity, price: price, client_order_id: client_order_id)
          if guard.halted?
            deny!(:order_denied_halt, Halted, "trading is halted: #{guard.reason&.dig(:reason) || 'no reason recorded'}",
                  symbol)
          end

          book(Ticket.new(symbol: symbol, quantity: quantity.to_f, price: price.to_f, client_order_id: client_order_id))
        end

        # Sell everything at the given prices. Trips the guard first, so nothing
        # can re-enter behind the flatten; closing is the one action a halt allows.
        # @return [Array<Fill>]
        def flatten(prices, reason: 'flatten requested', source: 'unknown')
          guard.trip(reason: reason, source: source)
          positions.keys.filter_map do |symbol|
            price = prices[symbol] || prices[symbol.to_sym]
            next audit.record(:flatten_unpriced, symbol: symbol) && nil if price.nil?

            book(Ticket.new(symbol: symbol, quantity: -quantity(symbol), price: price.to_f, client_order_id: nil),
                 event: :order_allowed_halt_close)
          end
        end

        # Orders needed to move the account to target weights -- without
        # sending them. Small differences are skipped: a rebalancer that chases
        # every tick of drift pays the spread forever.
        #
        # @param targets [Hash{String => Float}] { symbol => fraction of equity }
        # @param prices [Hash{String => Float}]
        # @return [Array<Hash>] [{ symbol:, quantity:, price:, value: }]
        def plan(targets, prices)
          total = equity(prices)
          (targets.keys.map(&:to_s) | positions.keys).filter_map do |symbol|
            price  = prices[symbol] || prices[symbol.to_sym]
            target = (targets[symbol] || targets[symbol.to_sym] || 0.0) * total
            next nil if price.nil?

            planned_order(symbol, target, price)
          end
        end

        # plan + order, one fill per planned order.
        # @return [Array<Fill>]
        def rebalance(targets, prices)
          plan(targets, prices).map do |planned|
            planned => { symbol:, quantity:, price: }
            order(symbol, quantity, price: price)
          end
        end

        private

        def planned_order(symbol, target, price)
          held = quantity(symbol) * price
          return nil if negligible?(target, held)

          diff = target - held
          { symbol: symbol, quantity: diff / price, price: price, value: diff }
        end

        # True when moving from `held` to `target` dollars is not worth an
        # order. Closing a position out is always worth it.
        def negligible?(target, held)
          closing = target.zero? && !held.zero?
          !closing && (target - held).abs < [MIN_ORDER, DRIFT_BAND * target.abs].max
        end

        def deny!(event, error, message, symbol)
          audit.record(event, symbol: symbol, message: message)
          raise error, message
        end

        def book(ticket, event: :order_ok)
          raise Rejected, 'order: quantity must be non-zero and price positive' unless ticket.bookable?

          cost = ticket.quantity.abs * ticket.price * fee
          check_funds!(ticket, cost)
          fill = apply_fill(ticket, cost)
          save_ledger
          audit.record(event, **fill)
          Fill.new(**fill)
        end

        # The paper account is a long-only cash account: no margin, no shorting.
        def check_funds!(ticket, cost)
          symbol  = ticket.symbol
          problem = ticket.refusal(cash, quantity(symbol), cost)
          deny!(:order_rejected, Rejected, problem, symbol) if problem
        end

        def apply_fill(ticket, cost)
          realized = update_position(ticket)
          @ledger[:cash] -= ticket.notional + cost
          @ledger[:seq]  += 1
          fill = { id: format('P%08d', @ledger[:seq]), **ticket.to_h.except(:client_order_id), fee: cost, realized: realized,
                   client_order_id: ticket.client_order_id, ts: Time.now.utc.iso8601 }
          fills << fill
          fill
        end

        # Average-cost netting. @return [Float] realized P&L of the part that was sold
        def update_position(ticket)
          symbol = ticket.symbol
          held, basis = positions.fetch(symbol, EMPTY_POSITION).values_at(:quantity, :cost)
          row = ticket.position_after(held, basis)
          if row
            positions[symbol] = row
          else
            positions.delete(symbol)
          end
          ticket.realized(basis)
        end

        def load_ledger(initial_cash)
          return { cash: initial_cash, initial_cash: initial_cash, positions: {}, fills: [], seq: 0 } unless File.exist?(ledger_path)

          data = JSON.parse(File.read(ledger_path), symbolize_names: true)
          data[:positions] = data[:positions].transform_keys(&:to_s)
          data
        end

        # Write to a temp file and rename: a reader never sees half a ledger.
        def save_ledger
          FileUtils.mkdir_p(directory)
          temp = "#{ledger_path}.#{Process.pid}.tmp"
          File.write(temp, JSON.pretty_generate(@ledger))
          File.rename(temp, ledger_path)
        end
      end
    end
  end
end
