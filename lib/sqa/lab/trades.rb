# lib/sqa/lab/trades.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Turns a priced position series into round-trip trades and trade statistics.
    #
    # A trade opens when the held weight leaves zero (or flips sign) and closes
    # when it returns to zero (or flips). Resizing without a sign change stays
    # inside the same trade. Each trade's `pnl` is its compounded contribution
    # to the account, costs included.
    module Trades
      Trade = Data.define(:entry_date, :exit_date, :side, :bars, :pnl, :open) do
        def win? = pnl.positive?
      end

      Summary = Data.define(:count, :wins, :losses, :win_rate, :profit_factor, :average_win,
                            :average_loss, :average_bars, :exposure, :turnover)

      # One bar of a priced position series: the weight held after its fill
      # (`now`) and the weight carried into it (`before`).
      Step = Data.define(:pnl, :index, :now, :before) do
        def side = Trades.side_of(now)
        def holding? = !now.zero?

        # Contribution of the bar on which a trade is entered at the open.
        def entry_leg = intraday - (now.abs * fee_rate)

        # Contribution of a later bar to a trade still open after its fill.
        def holding_leg = overnight + intraday - resize_cost

        # Contribution of the bar on which a trade is exited at the open.
        def exit_leg = overnight - (before.abs * fee_rate)

        def overnight = before * pnl.overnight[index]
        def intraday = now * pnl.intraday[index]

        # The per-side fee rate implied by this bar's cost.
        def fee_rate
          change = pnl.delta_w[index].abs
          change.zero? ? 0.0 : pnl.costs[index] / change
        end

        # A same-sign resize is paid for by the trade it belongs to.
        def resize_cost = side == Trades.side_of(before) ? pnl.costs[index] : 0.0
      end

      # A trade being built during one pass: mutable on purpose.
      OpenTrade = Struct.new(:side, :entry, :legs) do
        # The first bar added is the entry bar.
        def add(step) = legs << (legs.empty? ? step.entry_leg : step.holding_leg)

        # @param exit_date [Date] the exit bar's date (the last date when still open)
        # @param final_leg [Float, nil] the exit bar's contribution, if exited at an open
        # @param open [Boolean] true when the data ended with the trade still open
        def finish(exit_date, final_leg, open:)
          held = legs
          all  = final_leg ? held + [final_leg] : held
          Trade.new(entry_date: entry, exit_date: exit_date, side: side.positive? ? :long : :short,
                    bars: held.size, pnl: all.reduce(1.0) { |level, leg| level * (1.0 + leg) } - 1.0, open: open)
        end
      end

      module_function

      # @param pnl [Pnl::Result]
      # @param dates [Array<Date>]
      # @return [Array<Trade>]
      def extract(pnl, dates)
        prior  = pnl.prior
        trades = []
        open   = nil
        pnl.held.each_with_index do |now, i|
          open = advance(open, Step.new(pnl: pnl, index: i, now: now, before: prior[i]), dates[i], trades)
        end
        trades << open.finish(dates.last, nil, open: true) if open
        trades
      end

      # Close `open` when this bar leaves its side, open a trade when one
      # starts, and add the bar's leg. @return [OpenTrade, nil] the trade open after the bar
      def advance(open, step, date, trades)
        if open && open.side != step.side
          trades << open.finish(date, step.exit_leg, open: false)
          open = nil
        end
        open ||= OpenTrade.new(side: step.side, entry: date, legs: []) if step.holding?
        open&.add(step)
        open
      end

      def side_of(weight) = weight <=> 0.0

      # @param trades [Array<Trade>]
      # @param pnl [Pnl::Result]
      # @param periods_per_year [Float]
      # @return [Summary]
      def summarize(trades, pnl, periods_per_year)
        wins, losses = trades.partition(&:win?)
        bars   = pnl.held.size

        Summary.new(count: trades.size, wins: wins.size, losses: losses.size,
                    win_rate: ratio(wins.size, trades.size), profit_factor: profit_factor(wins, losses),
                    average_win: average(wins.map(&:pnl)), average_loss: average(losses.map(&:pnl)),
                    average_bars: average(trades.map { |t| t.bars.to_f }),
                    exposure: ratio(pnl.held.count { |weight| !weight.zero? }, bars),
                    turnover: ratio(pnl.delta_w.sum(&:abs) * periods_per_year, bars))
      end

      def ratio(numerator, denominator) = denominator.zero? ? 0.0 : numerator.to_f / denominator

      def average(values) = values.empty? ? 0.0 : values.sum / values.size

      def profit_factor(wins, losses)
        gross_loss = -losses.sum(&:pnl)
        gross_win  = wins.sum(&:pnl)
        return gross_win / gross_loss if gross_loss.positive?

        gross_win.positive? ? Float::INFINITY : 0.0
      end
    end
  end
end
