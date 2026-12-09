# lib/sqa/lab/exits.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Applies protective exits to a base position series.
    #
    # Hand-written exit loops are where backtests quietly cheat (selling at the
    # stop price a gap jumped straight over, or re-entering on the very bar
    # that stopped out). The rules here are fixed:
    #
    # * a trade's reference price is its FILL: the open after the signal bar
    # * an exit is DECIDED on a bar's close and FILLED at the next open --
    #   never at the stop level itself
    # * after an exit the position stays flat until the base signal changes
    #   side (or `cooldown_bars` flat bars have passed)
    module Exits
      Result = Data.define(:positions, :exits)
      Exit   = Data.define(:index, :date, :reason, :side)
      Rules  = Data.define(:stop_pct, :take_profit_pct, :trail_pct, :max_bars, :trigger, :cooldown_bars) do
        def any? = [stop_pct, take_profit_pct, trail_pct, max_bars].any?
      end

      # An open trade: mutable on purpose, it lives for one pass over the bars.
      Trade = Struct.new(:side, :fill, :best, :bars)

      module_function

      # @param positions [Array<Numeric, nil>] base target weights
      # @param bars [Bars]
      # @param stop_pct [Float, nil] exit once the trade is down this fraction from its fill
      # @param take_profit_pct [Float, nil] exit once it is up this fraction
      # @param trail_pct [Float, nil] exit once it gives back this fraction from its best price
      # @param max_bars [Integer, nil] exit after holding this many bars
      # @param trigger [:close, :intrabar] test levels against the close, or the bar's high/low
      # @param cooldown_bars [Integer, nil] re-enter after this many flat bars if the base still wants in
      # @return [Result]
      def apply(positions, bars, stop_pct: nil, take_profit_pct: nil, trail_pct: nil, max_bars: nil,
                trigger: :close, cooldown_bars: nil)
        rules = Rules.new(stop_pct:, take_profit_pct:, trail_pct:, max_bars:, trigger:, cooldown_bars:)
        raise Error, 'exits: give at least one of stop_pct, take_profit_pct, trail_pct, max_bars' unless rules.any?

        walk(Pnl.fill_forward(positions), bars, rules)
      end

      def walk(base, bars, rules)
        out   = []
        exits = []
        state = { trade: nil, blocked: nil, flat: 0 }

        base.each_with_index do |want, index|
          state[:trade] = live_trade(state[:trade], out.last || 0.0, bars.opens[index])
          release_block(state, want, rules)
          reason = state[:trade] && exit_reason(state[:trade], bars, index, rules)
          record_exit(state, exits, bars, index, reason) if reason
          out << (state[:blocked] == side_of(want) ? 0.0 : want)
        end
        Result.new(positions: out, exits: exits)
      end

      def side_of(weight) = weight <=> 0.0

      # The trade that is live during this bar, given the weight decided on the
      # previous close (filled at this bar's open).
      def live_trade(trade, previous, open)
        return nil if previous.zero?
        return trade if trade && trade.side == side_of(previous)

        Trade.new(side_of(previous), open, open, 0)
      end

      # Lift the post-exit block when the base signal changed side or the cooldown ran out.
      def release_block(state, want, rules)
        return unless state[:blocked]

        state[:flat] += 1
        cooled = rules.cooldown_bars && state[:flat] > rules.cooldown_bars
        state[:blocked] = nil if cooled || side_of(want) != state[:blocked]
      end

      def record_exit(state, exits, bars, index, reason)
        side = state[:trade].side
        exits << Exit.new(index: index, date: bars.dates[index], reason: reason, side: side.positive? ? :long : :short)
        state[:blocked] = side
        state[:flat]    = 0
      end

      # @return [Symbol, nil] why the trade exits on this bar, if it does
      def exit_reason(trade, bars, index, rules)
        trade.bars += 1
        adverse, favorable = test_prices(trade.side, bars, index, rules.trigger)
        reason = level_reason(trade, adverse, favorable, rules)
        trade.best = favorable if ((favorable - trade.best) * trade.side).positive?
        reason || (:max_bars if rules.max_bars && trade.bars >= rules.max_bars)
      end

      # The prices a level is tested against: the worst and best of the bar.
      def test_prices(side, bars, index, trigger)
        return [bars.closes[index], bars.closes[index]] if trigger == :close

        side.positive? ? [bars.lows[index], bars.highs[index]] : [bars.highs[index], bars.lows[index]]
      end

      def level_reason(trade, adverse, favorable, rules)
        side = trade.side
        return :stop if rules.stop_pct && move(side, adverse, trade.fill) <= -rules.stop_pct
        return :trailing_stop if rules.trail_pct && move(side, adverse, trade.best) <= -rules.trail_pct
        return :take_profit if rules.take_profit_pct && move(side, favorable, trade.fill) >= rules.take_profit_pct

        nil
      end

      # Signed fractional move from `reference` to `price`, positive when the trade gains.
      def move(side, price, reference) = side * ((price / reference) - 1.0)
    end
  end
end
