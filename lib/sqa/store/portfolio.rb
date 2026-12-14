# lib/sqa/store/portfolio.rb
# frozen_string_literal: true

require 'date'
require 'json'
require_relative 'base'

module SQA
  module Store
    # Persistent store for portfolios, their trades, positions, and valuation
    # history. Backed by `portfolio.db`.
    #
    # Unlike {SQA::Store::Market}, nothing in here can be re-fetched from an
    # API — it is the user's own record. That asymmetry is the whole reason the
    # two databases are separate files: `sqa.db` can be deleted to force a
    # refresh without putting trade history at risk.
    #
    # Not to be confused with {SQA::Portfolio}, the in-memory portfolio object
    # that {SQA::Backtest} drives. This class persists that object; it does not
    # replace it. Backtests and genetic-programming runs create thousands of
    # throwaway portfolios and must never touch the disk, so persistence is
    # always an explicit call.
    #
    # The class body holds portfolios, trades, positions and valuations; the
    # {Editing} and {Transfer} modules (included below) hold editing, and
    # copying / saving / loading / import / export.
    #
    # @example Recording a live trade
    #   store = SQA::Store::Portfolio.new("~/sqa_data/portfolio.db")
    #   id = store.create_portfolio(name: "Roth IRA", kind: "real", initial_cash: 25_000.0)
    #   store.record_trade(portfolio_id: id, ticker: "aapl", action: "buy",
    #                      shares: 10, price: 150.0)
    #
    # @example Building a watchlist
    #   id = store.create_portfolio(name: "Dividend Watch", kind: "watchlist")
    #   store.watch(id, ticker: "ko", price: 62.50)
    #
    class Portfolio < Base
      # A portfolio is one of exactly three kinds:
      #
      # - `real`      — a live account with real money behind it
      # - `simulated` — not real, but takes simulated trades (e.g. developing
      #                 an automated strategy)
      # - `watchlist` — not real and never trades; a collection of stocks held
      #                 together to compare their performance against each other
      KINDS = %w[real simulated watchlist].freeze

      # `open` records a starting basis without moving cash. It is how a real
      # account imports positions it holds but has no trade record for, and how
      # a watchlist admits a member.
      ACTIONS = %w[buy sell open].freeze

      # Watchlist members are opened at equal notional value rather than an
      # equal share count, so a $500 stock and a $5 stock stay comparable and
      # the portfolio's total value reads as an equal-weight index of members.
      DEFAULT_WATCH_NOTIONAL = 1_000.0

      # Attributes {#update_portfolio} will write. Deliberately excludes cash
      # and initial_cash: those are consequences of the trade history, not
      # things to be edited directly.
      EDITABLE_ATTRIBUTES = %w[name kind description broker currency commission opened_on closed_on].freeze

      # Copy modes accepted by {#copy_portfolio}.
      COPY_MODES = %i[trades positions].freeze

      # Version stamped into exported documents. An import that does not carry
      # this key is rejected rather than silently misread — the failure mode
      # that made loose JSON files in a shared directory unsafe in the first
      # place.
      EXPORT_FORMAT = 'sqa.portfolio'
      EXPORT_VERSION = 1

      # A position as it is written — the shape the cost-basis arithmetic
      # produces and the `positions` table stores.
      Holding = Data.define(:ticker, :shares, :avg_cost, :total_cost, :opened_on)

      class Holding
        # @param row [Hash, nil] A `positions` row
        # @return [Holding, nil] nil when nothing is held
        def self.from_row(row)
          return nil unless row

          new(ticker: row['ticker'], shares: row['shares'], avg_cost: row['avg_cost'],
              total_cost: row['total_cost'], opened_on: row['opened_on'])
        end

        # @return [Array] the positions-table column values, in column order
        def values = [ticker, shares, avg_cost, total_cost, opened_on]

        # Averages a purchase into the holding.
        #
        # @param fill [Fill] a buy or an open
        # @return [Holding]
        def add(fill)
          new_shares = shares + fill.shares
          cost       = total_cost + fill.total

          with(shares: new_shares, avg_cost: cost / new_shares, total_cost: cost)
        end

        # Average cost per share is unchanged by a partial sale; only the
        # remaining basis shrinks, proportionally.
        #
        # @param sold [Float] shares sold
        # @return [Holding, nil] nil when the sale closes the position entirely
        # @raise [SQA::BadParameterError] When more is sold than held
        def reduce_by(sold)
          owned = shares
          raise SQA::BadParameterError, "Insufficient shares: trying to sell #{sold}, holding #{owned}" if sold > owned
          return nil if sold == owned

          with(shares: owned - sold, total_cost: total_cost - (total_cost / owned * sold))
        end
      end

      # The part of a trade that the position arithmetic depends on.
      Fill = Data.define(:ticker, :action, :shares, :price, :total, :date)

      class Fill
        # @param row [Hash] A `trades` row
        # @return [Fill]
        def self.from_row(row)
          new(ticker: row['ticker'], action: row['action'], shares: row['shares'],
              price: row['price'], total: row['total'], date: row['traded_on'])
        end

        # @return [Boolean] true when the fill reduces a holding
        def sale? = action == 'sell'

        # @param held [Holding, nil] Existing holding, if any
        # @return [Holding] held with this buy/open averaged in, or a new holding
        def increase(held)
          return held.add(self) if held

          Holding.new(ticker:, shares:, avg_cost: price, total_cost: total, opened_on: date)
        end

        # @param held [Holding, nil]
        # @return [Holding, nil] nil when this sale closes the position entirely
        # @raise [SQA::BadParameterError] When nothing is held or too much is sold
        def reduce(held)
          raise SQA::BadParameterError, "No position in #{ticker}" unless held

          held.reduce_by(shares)
        end

        # `open` establishes a basis without a cash movement — it represents
        # shares already held, not shares bought.
        #
        # @param fee [Float] the trade's commission
        # @return [Float] the change to the portfolio's cash
        def cash_delta(fee)
          case action
          when 'buy'  then -(total + fee)
          when 'sell' then total - fee
          else             0.0
          end
        end
      end

      # Cost-basis arithmetic, extended onto Portfolio as its class methods.
      module CostBasis
        # Applies a buy or an open to a holding.
        #
        # Pure: no database, no instance state. A first purchase establishes
        # the basis; a subsequent one averages into it.
        #
        # @param fill [Fill]
        # @param held [Holding, nil] Existing holding, if any
        # @return [Holding] The resulting holding
        def increase(fill, held) = fill.increase(held)

        # Applies a sale to a holding.
        #
        # Pure, as {.increase} is.
        #
        # @param fill [Fill]
        # @param held [Holding, nil]
        # @return [Holding, nil] nil when the sale closes the position entirely
        # @raise [SQA::BadParameterError] When nothing is held or too much is sold
        def decrease(fill, held) = fill.reduce(held)
      end
      extend CostBasis

      # The keywords {#record_trade} takes besides portfolio_id:, normalized:
      # a lowercase ticker, a String action, Float shares and price.
      TradeRequest = Data.define(:ticker, :action, :shares, :price, :commission, :traded_on, :note)

      class TradeRequest
        # @param ticker [String]
        # @param action [String, Symbol] One of {ACTIONS}
        # @param shares [Numeric] Must be positive; fractional shares allowed
        # @param price [Numeric] Must be positive
        # @param commission [Float, nil] Defaults to the portfolio's commission
        # @param traded_on [Date, String]
        # @param note [String, nil]
        def initialize(ticker:, action:, shares:, price:, commission: nil, traded_on: Date.today, note: nil)
          super(ticker: ticker.to_s.strip.downcase, action: action.to_s, shares: shares.to_f,
                price: price.to_f, commission:, traded_on:, note:)
        end

        # @return [TradeRequest] self
        # @raise [SQA::BadParameterError] On an unknown action or a
        #   non-positive quantity
        def validate!
          error = Rules.action_error(action) || quantity_error
          raise SQA::BadParameterError, error if error

          self
        end

        # A watchlist only ever admits members (`open`); it never trades.
        #
        # @param record [Hash] the portfolios row traded in
        # @raise [SQA::BadParameterError] On a buy or sell in a watchlist
        def check_kind!(record)
          return unless record['kind'] == 'watchlist' && action != 'open'

          raise SQA::BadParameterError,
                "Watchlist '#{record['name']}' cannot #{action}; watchlists hold no positions to trade"
        end

        # @param default [Float, nil] the portfolio's commission
        # @return [Float] this trade's commission
        def fee(default) = (commission || default).to_f

        # @return [Float] shares * price
        def total = shares * price

        # @return [String] traded_on as an ISO-8601 date
        def date = Base.iso_date(traded_on)

        # @return [Fill]
        def fill = Fill.new(ticker:, action:, shares:, price:, total:, date:)

        # @param fee_amount [Float]
        # @return [Array] trades-table values from ticker through note
        def row_values(fee_amount) = [ticker, action, shares, price, total, fee_amount, date, note]

        private

        def quantity_error
          return 'Shares must be positive' unless shares.positive?

          'Price must be positive' unless price.positive?
        end
      end

      # The keywords {#create_portfolio} takes.
      NewPortfolio = Data.define(:name, :kind, :initial_cash, :commission, :description, :broker, :currency, :opened_on)

      class NewPortfolio
        # @param name [String] Unique, human-facing name
        # @param kind [String] One of {KINDS}
        # @param initial_cash [Float] Starting cash; meaningless for a watchlist
        # @param commission [Float] Flat per-trade commission
        # @param description [String, nil]
        # @param broker [String, nil] Only meaningful when kind is `real`
        # @param currency [String]
        # @param opened_on [Date, String] Inception date
        def initialize(name:, kind:, initial_cash: 0.0, commission: 0.0, description: nil,
                       broker: nil, currency: 'USD', opened_on: Date.today)
          super
        end

        # A new portfolio modelled on an existing (or exported) one.
        #
        # @param record [Hash] a portfolios row, or an export's portfolio section
        # @param overrides [Hash] attributes to use instead of the record's
        # @return [NewPortfolio] without a broker unless the kind is `real`
        def self.copy_of(record, **overrides)
          attributes = members.to_h { |member| [member, record[member.to_s]] }
          attributes[:currency] ||= 'USD'

          new(**attributes, **overrides).without_foreign_broker
        end

        # @return [NewPortfolio] self for a `real` portfolio, else a copy with no broker
        def without_foreign_broker = kind.to_s == 'real' ? self : with(broker: nil)

        # @return [Boolean]
        def watchlist? = kind.to_s == 'watchlist'

        # @param stamp [String] created_at / updated_at
        # @return [Array] portfolios-table values; a watchlist holds no cash
        def row_values(stamp)
          cash = watchlist? ? 0.0 : initial_cash.to_f
          [name, kind.to_s, description, broker, currency, cash, cash,
           commission.to_f, Base.iso_date(opened_on), stamp, stamp]
        end
      end

      # Turning a portfolio with buy/sell history into a watchlist.
      KindChange = Data.define(:name, :from, :to)

      class KindChange
        # @return [Boolean] true when the change makes a watchlist of another kind
        def into_watchlist? = from != to && to == 'watchlist'

        # @param id [Integer] the portfolio's id
        # @param traded [Integer] its buy/sell trade count
        # @return [String] why the change is refused, naming the alternative
        def refusal(id, traded)
          "Cannot convert #{name.inspect} to a watchlist: it has #{traded} buy/sell trades. " \
            "Copy it instead: copy_portfolio(#{id}, as: ..., kind: 'watchlist')"
        end
      end

      # How {#copy_portfolio} carries history into a target kind; see there.
      CopyMode = Data.define(:kind, :history)

      class CopyMode
        # @return [Symbol] :trades or :positions
        # @raise [SQA::BadParameterError] On an unknown mode, or :trades into a watchlist
        def mode
          return watchlist_mode if kind == 'watchlist'
          return default_mode if history.nil?

          requested_mode
        end

        private

        def watchlist_mode
          if history && history.to_sym == :trades
            raise SQA::BadParameterError,
                  'A watchlist holds no trades; copying into one is always history: :positions'
          end

          :positions
        end

        def default_mode = kind == 'real' ? :positions : :trades

        def requested_mode
          requested = history.to_sym
          return requested if COPY_MODES.include?(requested)

          raise SQA::BadParameterError, "Unknown copy mode #{history.inspect}; expected :trades or :positions"
        end
      end

      # Pure validation messages: nil when the value is acceptable.
      module Rules
        module_function

        # @param kind [String, Symbol]
        # @return [String, nil]
        def kind_error(kind)
          "Unknown portfolio kind #{kind.inspect}; expected one of #{KINDS.join(', ')}" unless KINDS.include?(kind.to_s)
        end

        # @param action [String]
        # @return [String, nil]
        def action_error(action)
          "Unknown trade action #{action.inspect}; expected one of #{ACTIONS.join(', ')}" unless ACTIONS.include?(action)
        end

        # @param keys [Array<Symbol, String>] attributes to edit
        # @return [String, nil]
        def edit_error(keys)
          unknown = keys.map(&:to_s) - EDITABLE_ATTRIBUTES
          "Cannot edit #{unknown.join(', ')}" unless unknown.empty?
        end

        # @param attrs [Hash] editable attribute => value
        # @return [Array(String, Array)] the SET clause and its values (dates ISO-8601)
        def assignments(attrs)
          clause = attrs.keys.map { |key| "#{key} = ?" }.join(', ')
          values = attrs.map { |key, value| %i[opened_on closed_on].include?(key) ? Base.iso_date(value) : value }
          [clause, values]
        end

        # @param document [Object] a parsed export
        # @return [String, nil] what makes it unreadable
        def export_problem(document)
          unless document.is_a?(Hash) && document['format'] == EXPORT_FORMAT
            return "Not an SQA portfolio export: expected a #{EXPORT_FORMAT.inspect} format key"
          end

          version = document['version']
          unless version.to_i.between?(1, EXPORT_VERSION)
            return "Unsupported export version #{version.inspect}; this build reads 1..#{EXPORT_VERSION}"
          end

          section = document['portfolio']
          return "Export has no 'portfolio' section" unless section.is_a?(Hash)

          "Export's portfolio has no name" if section['name'].to_s.empty?
        end
      end

      # Pure conversions between stored rows, {SQA::Portfolio} objects and
      # {#record_trade} keywords.
      module Rows
        module_function

        # trades-table columns that are also record_trade keywords.
        TRADE_KEYS = %i[ticker action shares price commission traded_on note].freeze

        # @param row [Hash] a trades row
        # @return [Hash] record_trade keywords replaying it verbatim
        def trade(row) = TRADE_KEYS.to_h { |key| [key, row[key.to_s]] }

        # @param row [Hash] a positions row
        # @param extra [Hash] more record_trade keywords (commission:, note:)
        # @return [Hash] record_trade keywords opening the same holding
        def opening(row, **extra)
          { ticker: row['ticker'], action: 'open', shares: row['shares'], price: row['avg_cost'],
            traded_on: row['opened_on'] || Date.today, **extra }
        end

        # A watchlist import opens the exported positions; anything else
        # replays the exported trades verbatim.
        #
        # @param document [Hash] a validated export
        # @param plan [NewPortfolio] the portfolio being imported into
        # @return [Array<Hash>] record_trade keywords
        def imported_trades(document, plan)
          return Array(document['positions']).map { |held| Rows.opening(held) } if plan.watchlist?

          Array(document['trades']).map { |row| Rows.trade(row) }
        end

        # @param row [Hash] a valuations row
        # @return [Hash] record_valuation keywords
        def valuation(row) = { cash: row['cash'], positions_value: row['positions_value'], valued_on: row['valued_on'] }

        # A portfolio loaded from the legacy portfolio.csv has positions but no
        # trades, because that file never carried any. Those holdings become
        # `open` rows; otherwise the trade history is authoritative and
        # positions re-derive from it.
        #
        # @param portfolio [SQA::Portfolio]
        # @return [Array<Hash>] record_trade keywords
        def memory_trades(portfolio)
          trades = portfolio.trades
          return trades.map { |trade| Rows.memory_trade(trade) } unless trades.empty?

          portfolio.positions.values.map { |position| Rows.memory_position(position) }
        end

        # @param trade [SQA::Portfolio::Trade]
        # @return [Hash] record_trade keywords
        def memory_trade(trade)
          { ticker: trade.ticker, action: trade.action.to_s, shares: trade.shares, price: trade.price,
            commission: trade.commission, traded_on: trade.date }
        end

        # @param position [SQA::Portfolio::Position]
        # @return [Hash] record_trade keywords opening it
        def memory_position(position)
          { ticker: position.ticker, action: 'open', shares: position.shares, price: position.avg_cost }
        end

        # Positions and cash are restored directly rather than by replaying
        # trades through {SQA::Portfolio#buy}, so a real account whose history
        # predates its recorded cash still loads faithfully.
        #
        # @param record [Hash] a portfolios row
        # @param position_rows [Array<Hash>]
        # @param trade_rows [Array<Hash>]
        # @return [SQA::Portfolio]
        def restore(record, position_rows, trade_rows)
          restored = SQA::Portfolio.new(initial_cash: record['initial_cash'], commission: record['commission'])
          restored.cash = record['cash']
          restored.positions.merge!(position_rows.to_h { |row| [row['ticker'], Rows.to_position(row)] })
          restored.trades.concat(trade_rows.map { |row| Rows.to_trade(row) })
          restored
        end

        # @param row [Hash] a positions row
        # @return [SQA::Portfolio::Position]
        def to_position(row)
          SQA::Portfolio::Position.new(row['ticker'], row['shares'], row['avg_cost'], row['total_cost'])
        end

        # @param row [Hash] a trades row
        # @return [SQA::Portfolio::Trade]
        def to_trade(row)
          SQA::Portfolio::Trade.new(row['ticker'], row['action'].to_sym, row['shares'], row['price'],
                                    Date.parse(row['traded_on']), row['total'], row['commission'])
        end
      end

      # Ordered, append-only DDL batches. See {Base#migrations}.
      #
      # @return [Array<String>]
      def migrations
        [<<~SQL]
          CREATE TABLE portfolios (
            id           INTEGER PRIMARY KEY,
            name         TEXT    NOT NULL UNIQUE,
            kind         TEXT    NOT NULL CHECK (kind IN ('real', 'simulated', 'watchlist')),
            description  TEXT,
            broker       TEXT,
            currency     TEXT    NOT NULL DEFAULT 'USD',
            initial_cash REAL    NOT NULL DEFAULT 0.0,
            cash         REAL    NOT NULL DEFAULT 0.0,
            commission   REAL    NOT NULL DEFAULT 0.0,
            opened_on    TEXT    NOT NULL,
            closed_on    TEXT,
            created_at   TEXT    NOT NULL,
            updated_at   TEXT    NOT NULL
          );

          CREATE TABLE trades (
            id           INTEGER PRIMARY KEY,
            portfolio_id INTEGER NOT NULL REFERENCES portfolios(id) ON DELETE CASCADE,
            ticker       TEXT    NOT NULL,
            action       TEXT    NOT NULL CHECK (action IN ('buy', 'sell', 'open')),
            shares       REAL    NOT NULL CHECK (shares > 0),
            price        REAL    NOT NULL CHECK (price > 0),
            total        REAL    NOT NULL,
            commission   REAL    NOT NULL DEFAULT 0.0,
            traded_on    TEXT    NOT NULL,
            note         TEXT,
            created_at   TEXT    NOT NULL
          );

          CREATE INDEX idx_trades_portfolio_date ON trades (portfolio_id, traded_on);
          CREATE INDEX idx_trades_ticker         ON trades (portfolio_id, ticker);

          CREATE TABLE positions (
            portfolio_id INTEGER NOT NULL REFERENCES portfolios(id) ON DELETE CASCADE,
            ticker       TEXT    NOT NULL,
            shares       REAL    NOT NULL CHECK (shares > 0),
            avg_cost     REAL    NOT NULL,
            total_cost   REAL    NOT NULL,
            opened_on    TEXT,
            updated_at   TEXT    NOT NULL,
            PRIMARY KEY (portfolio_id, ticker)
          ) WITHOUT ROWID;

          CREATE TABLE valuations (
            portfolio_id    INTEGER NOT NULL REFERENCES portfolios(id) ON DELETE CASCADE,
            valued_on       TEXT    NOT NULL,
            cash            REAL    NOT NULL,
            positions_value REAL    NOT NULL,
            total_value     REAL    NOT NULL,
            PRIMARY KEY (portfolio_id, valued_on)
          ) WITHOUT ROWID;
        SQL
      end

      #############################################
      ## Portfolios

      # Creates a portfolio.
      #
      # @param attributes [Hash] name:, kind: and the optional initial_cash:,
      #   commission:, description:, broker:, currency:, opened_on: (see {NewPortfolio})
      # @return [Integer] The new portfolio's id
      # @raise [SQA::BadParameterError] If kind is not one of {KINDS}
      def create_portfolio(**attributes) = insert_portfolio(NewPortfolio.new(**attributes))

      # @param name [String]
      # @return [Hash, nil]
      def portfolio(name) = db.get_first_row('SELECT * FROM portfolios WHERE name = ?', [name])

      # @param id [Integer]
      # @return [Hash, nil]
      def portfolio_by_id(id) = db.get_first_row('SELECT * FROM portfolios WHERE id = ?', [id])

      # @param kind [String, nil] Restrict to one of {KINDS}
      # @return [Array<Hash>]
      def portfolios(kind: nil)
        return db.execute('SELECT * FROM portfolios ORDER BY name') if kind.nil?

        validate_kind!(kind)
        db.execute('SELECT * FROM portfolios WHERE kind = ? ORDER BY name', [kind.to_s])
      end

      # Deletes a portfolio and, by cascade, its trades, positions, and
      # valuations.
      #
      # @param id [Integer]
      # @return [Integer] Rows deleted
      def delete_portfolio(id)
        db.execute('DELETE FROM portfolios WHERE id = ?', [id])
        db.changes
      end

      #############################################
      ## Trades

      # Records a trade and applies it to the portfolio's cash and positions,
      # atomically.
      #
      # Trades are the source of truth; the `positions` table is a materialized
      # view maintained here and rebuildable via {#rebuild_positions!}.
      #
      # @param portfolio_id [Integer]
      # @param trade [Hash] ticker:, action:, shares:, price: and the optional
      #   commission:, traded_on:, note: (see {TradeRequest})
      # @return [Integer] The new trade's id
      # @raise [SQA::BadParameterError] On unknown action, non-positive
      #   quantities, a watchlist trade, or a sale exceeding the position
      def record_trade(portfolio_id:, **trade)
        request = TradeRequest.new(**trade).validate!
        record  = find_portfolio!(portfolio_id)
        request.check_kind!(record)
        fee = request.fee(record['commission'])

        transaction { insert_trade(portfolio_id, request, fee) }
      end

      # Adds a stock to a watchlist at equal notional value.
      #
      # @param portfolio_id [Integer]
      # @param ticker [String]
      # @param price [Numeric] Price on the day the stock was added
      # @param notional [Float] Dollar value to notionally allocate
      # @param on [Date, String]
      # @return [Integer] The new trade's id
      def watch(portfolio_id, ticker:, price:, notional: DEFAULT_WATCH_NOTIONAL, on: Date.today)
        record_trade(
          portfolio_id:,
          ticker:,
          action:    'open',
          shares:    notional.to_f / price,
          price:,
          traded_on: on
        )
      end

      # @param portfolio_id [Integer]
      # @param ticker [String, nil] Restrict to a single symbol
      # @return [Array<Hash>] Trades in chronological order
      def trades(portfolio_id, ticker: nil)
        return db.execute('SELECT * FROM trades WHERE portfolio_id = ? ORDER BY traded_on, id', [portfolio_id]) if ticker.nil?

        db.execute(
          'SELECT * FROM trades WHERE portfolio_id = ? AND ticker = ? ORDER BY traded_on, id',
          [portfolio_id, normalize(ticker)]
        )
      end

      #############################################
      ## Positions

      # @param portfolio_id [Integer]
      # @return [Array<Hash>]
      def positions(portfolio_id) = db.execute('SELECT * FROM positions WHERE portfolio_id = ? ORDER BY ticker', [portfolio_id])

      # @param portfolio_id [Integer]
      # @param ticker [String]
      # @return [Hash, nil]
      def position(portfolio_id, ticker)
        db.get_first_row('SELECT * FROM positions WHERE portfolio_id = ? AND ticker = ?', [portfolio_id, normalize(ticker)])
      end

      # Recomputes every position from the trade history, discarding the
      # materialized rows first.
      #
      # Use this to verify the `positions` table has not drifted from `trades`,
      # or after editing trades directly.
      #
      # @param portfolio_id [Integer]
      # @return [Integer] Number of open positions after the rebuild
      def rebuild_positions!(portfolio_id)
        transaction do
          db.execute('DELETE FROM positions WHERE portfolio_id = ?', [portfolio_id])
          trades(portfolio_id).each { |trade| apply_to_position(portfolio_id, Fill.from_row(trade)) }
        end

        db.get_first_value('SELECT COUNT(*) FROM positions WHERE portfolio_id = ?', [portfolio_id]).to_i
      end

      #############################################
      ## Valuations

      # Records a portfolio's value on a date. Re-recording the same date
      # overwrites it, so a re-run of a valuation job is idempotent.
      #
      # @param portfolio_id [Integer]
      # @param cash [Float]
      # @param positions_value [Float]
      # @param valued_on [Date, String]
      # @return [Float] The total value written
      def record_valuation(portfolio_id:, cash:, positions_value:, valued_on: Date.today)
        amounts = [cash.to_f, positions_value.to_f]
        total   = amounts.sum

        db.execute(<<~SQL, [portfolio_id, Base.iso_date(valued_on), *amounts, total])
          INSERT INTO valuations (portfolio_id, valued_on, cash, positions_value, total_value)
          VALUES (?, ?, ?, ?, ?)
          ON CONFLICT(portfolio_id, valued_on) DO UPDATE SET
            cash            = excluded.cash,
            positions_value = excluded.positions_value,
            total_value     = excluded.total_value
        SQL

        total
      end

      # The equity curve, oldest first.
      #
      # @param portfolio_id [Integer]
      # @return [Array<Hash>]
      def valuations(portfolio_id) = db.execute('SELECT * FROM valuations WHERE portfolio_id = ? ORDER BY valued_on', [portfolio_id])

      # Updating a portfolio's editable attributes.
      module Editing
        # Updates a portfolio's editable attributes.
        #
        # Cash and positions are never edited here — they are consequences of the
        # trade history. Change them by recording trades.
        #
        # @param id [Integer]
        # @param attrs [Hash] Any of :name, :kind, :description, :broker,
        #   :currency, :commission, :opened_on, :closed_on
        # @return [Hash] The updated portfolio row
        # @raise [SQA::BadParameterError] On an unknown attribute, an unknown
        #   kind, or a kind change the existing history cannot support
        def update_portfolio(id, **attrs)
          record = find_portfolio!(id)
          refuse!(Rules.edit_error(attrs.keys))
          return record if attrs.empty?

          check_kind_edit!(id, record, attrs)
          write_attributes(id, attrs)

          portfolio_by_id(id)
        end

        private

        def check_kind_edit!(id, record, attrs)
          return unless attrs.key?(:kind)

          new_kind = attrs[:kind]
          validate_kind!(new_kind)
          validate_kind_change!(id, KindChange.new(name: record['name'], from: record['kind'], to: new_kind.to_s))
        end

        # A watchlist has no trades, so a portfolio carrying buy/sell history
        # cannot become one in place without discarding that history. Copying is
        # the honest operation, so the error names it.
        def validate_kind_change!(id, change)
          return unless change.into_watchlist?

          traded = db.get_first_value(
            "SELECT COUNT(*) FROM trades WHERE portfolio_id = ? AND action IN ('buy', 'sell')", [id]
          ).to_i
          return if traded.zero?

          raise SQA::BadParameterError, change.refusal(id, traded)
        end

        def write_attributes(id, attrs)
          clause, values = Rules.assignments(attrs)

          db.execute("UPDATE portfolios SET #{clause}, updated_at = ? WHERE id = ?", values + [Base.now, id])
        end
      end
      include Editing

      # Copying, saving and loading {SQA::Portfolio} objects, import, export
      # and backup.
      module Transfer
        # The keywords {#save_portfolio} takes besides as:.
        SaveOptions = Data.define(:kind, :replace)

        class SaveOptions
          # kind: one of {KINDS}; replace: overwrite an existing portfolio of that name.
          DEFAULTS = { kind: 'simulated', replace: false }.freeze

          # @param options [Hash] any of kind:, replace:
          # @return [SaveOptions] DEFAULTS overridden by options
          # @raise [ArgumentError] On any other keyword
          def self.from(options) = new(**DEFAULTS, **options)
        end

        #############################################
        ## Bridging to SQA::Portfolio

        # Persists an in-memory {SQA::Portfolio}.
        #
        # {SQA::Backtest} and {SQA::GeneticProgram} create thousands of throwaway
        # portfolios, so nothing is ever written implicitly — persistence only
        # happens through this call.
        #
        # @param portfolio [SQA::Portfolio] The object to persist
        # @param as [String] Name to store it under
        # @param options [Hash] kind: (one of {KINDS}; default 'simulated') and
        #   replace: (overwrite an existing portfolio of that name; default false)
        # @return [Integer] The portfolio's id
        # @raise [SQA::BadParameterError] On a name clash without `replace: true`
        def save_portfolio(portfolio, as:, **options)
          settings = SaveOptions.from(options)
          validate_kind!(settings.kind)
          existing = replaceable(as, settings)

          transaction do
            delete_portfolio(existing['id']) if existing

            id = create_portfolio(name: as, kind: settings.kind, initial_cash: portfolio.initial_cash,
                                  commission: portfolio.commission)
            write_in_memory_state(id, portfolio)

            id
          end
        end

        # Rebuilds an in-memory {SQA::Portfolio} from stored state (see {Rows.restore}).
        #
        # @param name [String]
        # @return [SQA::Portfolio]
        # @raise [SQA::BadParameterError] If no such portfolio exists
        def load_portfolio(name)
          record = portfolio(name) or raise SQA::BadParameterError, "No portfolio named #{name.inspect}"
          id     = record['id']

          Rows.restore(record, positions(id), trades(id))
        end

        #############################################
        ## Copying

        # Copies a portfolio, optionally into a different kind.
        #
        # Two copy modes, because they mean different things:
        #
        # - `:trades` replays the full trade history into the new portfolio, so
        #   cash and positions are re-derived exactly.
        # - `:positions` carries only the *current* holdings across, as `open`
        #   rows — the new portfolio holds the same stocks with the same cost
        #   basis but claims no trade history.
        #
        # The default depends on the target kind, and the defaults are the
        # cautious reading:
        #
        # - Copying **into `real`** defaults to `:positions`. Replaying simulated
        #   trades into a real portfolio would assert that trades happened with
        #   real money when they did not; `open` states the holding without
        #   fabricating its history. Pass `history: :trades` to override.
        # - Copying **into `watchlist`** is always `:positions` — a watchlist has
        #   no trades to hold, only members.
        # - Everything else defaults to `:trades`.
        #
        # @param id [Integer] Source portfolio
        # @param as [String] Name for the copy; must be unused
        # @param kind [String, nil] Target kind; defaults to the source's
        # @param history [Symbol, nil] `:trades` or `:positions`
        # @param initial_cash [Float, nil] Starting cash; defaults to the source's
        # @return [Integer] The new portfolio's id
        # @raise [SQA::BadParameterError] On unknown kind/mode or a duplicate name
        def copy_portfolio(id, as:, kind: nil, history: nil, initial_cash: nil)
          plan = NewPortfolio.copy_of(find_portfolio!(id), **{ name: as, kind:, initial_cash: }.compact)
          check_new!(plan)
          mode = CopyMode.new(kind: plan.kind.to_s, history:).mode

          transaction do
            copy_id = insert_portfolio(plan)
            mode == :trades ? replay_trades(id, copy_id) : replay_positions(id, copy_id)

            copy_id
          end
        end

        #############################################
        ## Import / export / backup

        # Builds a self-contained document describing one portfolio.
        #
        # @param id [Integer]
        # @return [Hash] Portfolio, trades, positions, and valuations
        def export_portfolio(id)
          record = find_portfolio!(id)

          {
            'format'      => EXPORT_FORMAT,
            'version'     => EXPORT_VERSION,
            'exported_at' => Base.now,
            'portfolio'   => record.except('id'),
            'trades'      => trades(id).map { |row| row.except('id', 'portfolio_id') },
            'positions'   => positions(id).map { |row| row.except('portfolio_id') },
            'valuations'  => valuations(id).map { |row| row.except('portfolio_id') }
          }
        end

        # Writes {#export_portfolio} to a file as pretty JSON.
        #
        # @param id [Integer]
        # @param path [String, Pathname]
        # @return [Pathname] The file written
        def export_portfolio_to_file(id, path)
          write_json(Pathname.new(path.to_s).expand_path, export_portfolio(id))
        end

        # Writes a timestamped export into a directory.
        #
        # @param id [Integer]
        # @param dir [String, Pathname]
        # @param at [Time] Timestamp for the filename
        # @return [Pathname] The file written
        def backup_portfolio(id, dir, at: Time.now)
          slug = find_portfolio!(id)['name'].downcase.gsub(/[^a-z0-9]+/, '-').gsub(/\A-|-\z/, '')

          export_portfolio_to_file(id, Pathname.new(dir.to_s) + "#{slug}-#{at.utc.strftime('%Y%m%dT%H%M%SZ')}.json")
        end

        # Imports a portfolio from a document or a file written by
        # {#export_portfolio_to_file}.
        #
        # The document's `format` and `version` keys are verified before anything
        # is read out of it, so pointing this at an unrelated JSON file fails
        # loudly instead of producing an empty portfolio.
        #
        # @param source [Hash, String, Pathname] Document or path to one
        # @param as [String, nil] Rename on import; required if the name is taken
        # @param kind [String, nil] Re-kind on import
        # @return [Integer] The new portfolio's id
        # @raise [SQA::BadParameterError] On a malformed document or name clash
        def import_portfolio(source, as: nil, kind: nil)
          document = read_export(source)
          validate_export!(document)

          plan = NewPortfolio.copy_of(document['portfolio'], **{ name: as, kind: }.compact)
          check_new!(plan, '; pass as: to rename')

          transaction do
            id = insert_portfolio(plan)
            import_rows(id, document, plan)

            id
          end
        end

        private

        # @return [Hash, nil] the portfolio named `name`, which settings allow replacing
        # @raise [SQA::BadParameterError] When it exists and settings don't allow it
        def replaceable(name, settings)
          existing = portfolio(name)
          return existing unless existing && !settings.replace

          raise SQA::BadParameterError, "A portfolio named #{name.inspect} already exists; pass replace: true to overwrite"
        end

        # @raise [SQA::BadParameterError] On an unknown kind or a name in use
        def check_new!(plan, advice = nil)
          validate_kind!(plan.kind)
          name = plan.name
          raise SQA::BadParameterError, "A portfolio named #{name.inspect} already exists#{advice}" if portfolio(name)
        end

        def replay_trades(source_id, copy_id)
          trades(source_id).each { |row| record_trade(portfolio_id: copy_id, **Rows.trade(row)) }
        end

        # Current holdings become `open` rows: same stock, same cost basis, no
        # claim about how the shares were acquired.
        def replay_positions(source_id, copy_id)
          note = "copied from portfolio #{source_id}"
          positions(source_id).each do |held|
            record_trade(portfolio_id: copy_id, **Rows.opening(held, commission: 0.0, note:))
          end
        end

        def read_export(source)
          source.is_a?(Hash) ? source : JSON.parse(Pathname.new(source.to_s).expand_path.read)
        end

        def validate_export!(document) = refuse!(Rules.export_problem(document))

        # Import is a faithful restore: trades are replayed verbatim. That is the
        # difference from {#copy_portfolio}, which derives a *new* portfolio and
        # therefore defaults to the cautious positions-only reading.
        def import_rows(id, document, plan)
          Rows.imported_trades(document, plan).each { |args| record_trade(portfolio_id: id, **args) }
          Array(document['valuations']).each { |row| record_valuation(portfolio_id: id, **Rows.valuation(row)) }
        end

        def write_in_memory_state(id, portfolio)
          Rows.memory_trades(portfolio).each { |args| record_trade(portfolio_id: id, **args) }
        end

        def write_json(target, document)
          target.dirname.mkpath
          target.write(JSON.pretty_generate(document))
          target
        end
      end
      include Transfer

      private

      def find_portfolio!(id)
        portfolio_by_id(id) or raise SQA::BadParameterError, "No portfolio with id #{id}"
      end

      def insert_portfolio(plan)
        validate_kind!(plan.kind)

        db.execute(<<~SQL, plan.row_values(Base.now))
          INSERT INTO portfolios (name, kind, description, broker, currency,
                                  initial_cash, cash, commission, opened_on,
                                  created_at, updated_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        SQL

        db.last_insert_row_id
      end

      def insert_trade(portfolio_id, request, fee)
        db.execute(<<~SQL, [portfolio_id, *request.row_values(fee), Base.now])
          INSERT INTO trades (portfolio_id, ticker, action, shares, price,
                              total, commission, traded_on, note, created_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        SQL

        trade_id = db.last_insert_row_id
        fill     = request.fill
        apply_to_position(portfolio_id, fill)
        apply_to_cash(portfolio_id, fill.cash_delta(fee))

        trade_id
      end

      def normalize(ticker) = ticker.to_s.strip.downcase

      def validate_kind!(kind) = refuse!(Rules.kind_error(kind))

      # @param error [String, nil] a Rules message
      # @raise [SQA::BadParameterError] carrying it, unless it is nil
      def refuse!(error)
        raise SQA::BadParameterError, error if error
      end

      # Mirrors SQA::Portfolio#buy / #sell cost-basis arithmetic so the stored
      # position matches what the in-memory object would have computed.
      #
      # The arithmetic lives in {.increase} and {.decrease}, which are pure
      # class methods over value objects — no database, independently testable,
      # and immune to the argument transposition that a six-positional writer
      # invites.
      def apply_to_position(portfolio_id, fill)
        ticker  = fill.ticker
        held    = Holding.from_row(position(portfolio_id, ticker))
        updated = fill.sale? ? self.class.decrease(fill, held) : self.class.increase(fill, held)

        updated.nil? ? drop_position(portfolio_id, ticker) : write_position(portfolio_id, updated)
      end

      def drop_position(portfolio_id, ticker)
        db.execute('DELETE FROM positions WHERE portfolio_id = ? AND ticker = ?', [portfolio_id, ticker])
      end

      def write_position(portfolio_id, holding)
        db.execute(<<~SQL, [portfolio_id, *holding.values, Base.now])
          INSERT INTO positions (portfolio_id, ticker, shares, avg_cost, total_cost, opened_on, updated_at)
          VALUES (?, ?, ?, ?, ?, ?, ?)
          ON CONFLICT(portfolio_id, ticker) DO UPDATE SET
            shares     = excluded.shares,
            avg_cost   = excluded.avg_cost,
            total_cost = excluded.total_cost,
            updated_at = excluded.updated_at
        SQL
      end

      # @param portfolio_id [Integer]
      # @param delta [Float] change to cash; nothing is written when zero
      def apply_to_cash(portfolio_id, delta)
        return if delta.zero?

        db.execute(
          'UPDATE portfolios SET cash = cash + ?, updated_at = ? WHERE id = ?',
          [delta, Base.now, portfolio_id]
        )
      end
    end
  end
end
