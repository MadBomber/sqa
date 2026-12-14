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
        def self.from(options)
          new(stop_pct: nil, take_profit_pct: nil, trail_pct: nil, max_bars: nil, trigger: :close, cooldown_bars: nil,
              **options)
        end

        def any? = [stop_pct, take_profit_pct, trail_pct, max_bars].any?

        # How exit levels are tested: against the close, or the bar's high/low.
        def trigger_rule = trigger == :close ? CloseTrigger : IntrabarTrigger
      end

      # An open trade: mutable on purpose, it lives for one pass over the bars.
      Trade = Struct.new(:side, :fill, :best, :bars)

      # The state of one pass over the bars: mutable on purpose, like Trade.
      Walk = Struct.new(:trade, :blocked, :flat, :positions, :exits)

      # Levels tested against the close: worst and best price are both the close.
      module CloseTrigger
        def self.prices(_side, bars, index)
          close = bars.closes[index]
          [close, close]
        end
      end

      # Levels tested against the bar's range.
      module IntrabarTrigger
        # [adverse, favorable]: the low and high of a long, the high and low of a short.
        def self.prices(side, bars, index)
          [bars.lows[index], bars.highs[index]].minmax_by { |price| price * side }
        end
      end

      module_function

      # @param positions [Array<Numeric, nil>] base target weights
      # @param bars [Bars]
      # @param options [Hash] the exit rules, each optional (give at least one of the first four):
      #   stop_pct: [Float, nil] exit once the trade is down this fraction from its fill
      #   take_profit_pct: [Float, nil] exit once it is up this fraction
      #   trail_pct: [Float, nil] exit once it gives back this fraction from its best price
      #   max_bars: [Integer, nil] exit after holding this many bars
      #   trigger: [:close, :intrabar] test levels against the close (default), or the bar's high/low
      #   cooldown_bars: [Integer, nil] re-enter after this many flat bars if the base still wants in
      # @return [Result]
      def apply(positions, bars, **options)
        rules = Rules.from(options)
        raise Error, 'exits: give at least one of stop_pct, take_profit_pct, trail_pct, max_bars' unless rules.any?

        walk(Pnl.fill_forward(positions), bars, rules)
      end

      def walk(base, bars, rules)
        state = Walk.new(trade: nil, blocked: nil, flat: 0, positions: [], exits: [])
        base.each_with_index { |want, index| step(state, want, bars, index, rules) }
        Result.new(positions: state.positions, exits: state.exits)
      end

      # Advance the pass by one bar: update the live trade, maybe exit it, and
      # record the position actually held.
      def step(state, want, bars, index, rules)
        positions = state.positions
        trade = state.trade = live_trade(state.trade, positions.last || 0.0, bars.opens[index])
        release_block(state, want, rules)
        reason = trade && exit_reason(trade, bars, index, rules)
        record_exit(state, bars, index, reason) if reason
        positions << (state.blocked == side_of(want) ? 0.0 : want)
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
        blocked = state.blocked
        return unless blocked

        flat   = state.flat += 1
        limit  = rules.cooldown_bars
        cooled = limit && flat > limit
        state.blocked = nil if cooled || side_of(want) != blocked
      end

      def record_exit(state, bars, index, reason)
        side = state.trade.side
        state.exits << Exit.new(index: index, date: bars.dates[index], reason: reason, side: side.positive? ? :long : :short)
        state.blocked = side
        state.flat    = 0
      end

      # @return [Symbol, nil] why the trade exits on this bar, if it does
      def exit_reason(trade, bars, index, rules)
        trade.bars += 1
        adverse, favorable = rules.trigger_rule.prices(trade.side, bars, index)
        reason = level_reason(trade, adverse, favorable, rules)
        trade.best = favorable if ((favorable - trade.best) * trade.side).positive?
        reason || (:max_bars if rules.max_bars && trade.bars >= rules.max_bars)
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
