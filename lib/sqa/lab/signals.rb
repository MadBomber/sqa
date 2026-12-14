# lib/sqa/lab/signals.rb
# frozen_string_literal: true

require 'ostruct'

module SQA
  module Lab
    # Signal builders: bars in, one target weight per bar out.
    #
    # A signal function must be PURE and causal -- the weight for bar t may use
    # bars 0..t only -- and must not shift its output: the engine applies the
    # next-open fill lag itself. nil means "keep the previous weight".
    # Indicator math comes from sqa-tai (SQAI); only position logic lives here.
    module Signals
      DIRECTION_SIGNS = { above: 1 }.freeze # any other direction latches below
      ACTION_WEIGHTS  = { buy: 1.0, sell: 0.0 }.freeze # :hold (or anything else) keeps the weight

      module_function

      # Long while the fast SMA is above the slow SMA, otherwise flat.
      def sma_cross(bars, fast:, slow:)
        quick = indicator(bars) { |closes| SQAI.sma(closes, period: fast) }
        lazy  = indicator(bars) { |closes| SQAI.sma(closes, period: slow) }
        quick.zip(lazy).map do |a, b|
          if a && b
            a > b ? 1.0 : 0.0
          end
        end
      end

      # Mean reversion: go long when RSI drops below `entry`, flat once it recovers above `exit`.
      def rsi_reversion(bars, entry:, exit:, period: 14)
        rsi = indicator(bars) { |closes| SQAI.rsi(closes, period: period) }
        hysteresis(rsi, enter: entry, exit: exit, direction: :below)
      end

      # Channel breakout: long on a close above the prior `entry`-bar high,
      # flat on a close below the prior `exit`-bar low.
      def breakout(bars, entry:, exit:)
        closes = bars.closes
        upper  = prior_extreme(bars.highs, entry, :max)
        lower  = prior_extreme(bars.lows, exit, :min)
        closes.each_index.map do |i|
          next nil unless upper[i] && lower[i]
          next 1.0 if closes[i] > upper[i]

          closes[i] < lower[i] ? 0.0 : nil
        end
      end

      # A two-threshold latch. `direction: :above` turns on when the value
      # rises past `enter` and off when it falls below `exit`; `:below` is the
      # mirror image. Between the thresholds the previous weight is kept.
      def hysteresis(values, enter:, exit:, direction: :above, weight: 1.0)
        sign = DIRECTION_SIGNS.fetch(direction, -1)
        values.map do |value|
          next nil if value.nil?
          next weight if ((value - enter) * sign).positive?

          ((value - exit) * sign).negative? ? 0.0 : nil
        end
      end

      # Adapt a classic SQA strategy (.trade(vector) -> :buy / :sell / :hold)
      # to a position series: :buy = fully long, :sell = flat, :hold = keep.
      # Each bar sees only the prices up to and including itself.
      def from_strategy(strategy, bars, min_bars: 30)
        closes = bars.closes
        closes.each_index.map do |i|
          next nil if i + 1 < min_bars

          weight_for(strategy.trade(OpenStruct.new(prices: closes[0..i])))
        end
      end

      def weight_for(action) = ACTION_WEIGHTS[action]

      # Run a TA-Lib style indicator and left-pad its (shorter) output with nil
      # so index i lines up with bar i. Too little data yields all nil.
      def indicator(bars)
        values = yield(bars.closes)
        Array.new(bars.size - values.size) + values
      rescue StandardError
        Array.new(bars.size)
      end

      # Highest high / lowest low of the `window` bars BEFORE each bar.
      def prior_extreme(values, window, pick)
        values.each_index.map { |i| i >= window ? values[(i - window)...i].public_send(pick) : nil }
      end
    end
  end
end
