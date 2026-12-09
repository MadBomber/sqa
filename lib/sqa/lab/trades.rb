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

      module_function

      # @param pnl [Pnl::Result]
      # @param dates [Array<Date>]
      # @return [Array<Trade>]
      def extract(pnl, dates)
        held   = pnl.held
        prior  = pnl.prior
        trades = []
        open   = nil

        held.each_index do |i|
          now    = held[i]
          before = prior[i]
          if open && side_of(now) != open[:side]
            trades << close(open, dates[i], exit_leg(pnl, i, before), open: false)
            open = nil
          end
          open ||= { side: side_of(now), entry: dates[i], legs: [], first: i } unless now.zero?
          open[:legs] << holding_leg(pnl, i, now, before, open[:first]) if open
        end
        trades << close(open, dates.last, nil, open: true) if open
        trades
      end

      def side_of(weight) = weight <=> 0.0

      # Contribution of bar `i` to a trade that is (still) open after its fill.
      def holding_leg(pnl, index, now, before, first)
        intraday = now * pnl.intraday[index]
        return intraday - (now.abs * entry_fee_rate(pnl, index)) if index == first

        (before * pnl.overnight[index]) + intraday - resize_cost(pnl, index, now, before)
      end

      # Contribution of the bar on which a trade is exited at the open.
      def exit_leg(pnl, index, before)
        (before * pnl.overnight[index]) - (before.abs * entry_fee_rate(pnl, index))
      end

      # The per-side fee rate implied by bar `index`'s cost.
      def entry_fee_rate(pnl, index)
        change = pnl.delta_w[index].abs
        change.zero? ? 0.0 : pnl.costs[index] / change
      end

      # A same-sign resize is paid for by the trade it belongs to.
      def resize_cost(pnl, index, now, before)
        side_of(now) == side_of(before) ? pnl.costs[index] : 0.0
      end

      def close(state, exit_date, final_leg, open:)
        legs = final_leg ? state[:legs] + [final_leg] : state[:legs]
        Trade.new(entry_date: state[:entry], exit_date: exit_date, side: state[:side].positive? ? :long : :short,
                  bars: state[:legs].size, pnl: legs.reduce(1.0) { |level, leg| level * (1.0 + leg) } - 1.0, open: open)
      end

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
