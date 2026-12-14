# lib/sqa/lab/pnl.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Prices a target-position series with no lookahead.
    #
    # `positions[t]` is the weight the strategy wants after seeing bar t's
    # close (1.0 = fully long, 0.0 = flat, -1.0 = fully short, nil = keep the
    # previous weight). It is filled at bar t+1's OPEN, so:
    #
    #   overnight[t] = open[t] / close[t-1] - 1   earned by the weight held before the fill
    #   intraday[t]  = close[t] / open[t] - 1     earned by the weight held after the fill
    #   cost[t]      = |change in weight| * fee
    #
    # The series always starts flat, which is what lets a slice of history be
    # priced on its own (parameter scans, walk-forward windows).
    module Pnl
      Result = Data.define(:returns, :held, :delta_w, :costs, :overnight, :intraday) do
        # Weight carried into each bar (before that bar's fill).
        def prior = Pnl.lag(held, 1)
      end

      # Weight changes below this are float noise, not trades.
      TRADE_PRECISION = 4

      module_function

      # @param bars [Bars]
      # @param positions [Array<Numeric, nil>] target weight decided at each close
      # @param fee [Float] per-side cost rate
      # @return [Result]
      def price(bars, positions, fee:)
        raise Error, "positions (#{positions.size}) and bars (#{bars.size}) differ in length" unless positions.size == bars.size

        held, prior = holdings(positions)
        legs   = price_legs(bars)
        delta  = weight_changes(held, prior)
        costs  = delta.map { |change| change.abs * fee }

        Result.new(returns: combine(held, prior, legs, costs), held: held, delta_w: delta,
                   costs: costs, overnight: legs.first, intraday: legs.last)
      end

      # @return [Array(Array<Float>, Array<Float>)] the weight held during each
      #   bar (after its fill) and the weight carried into it
      def holdings(positions)
        target = fill_forward(positions)
        [lag(target, 1), lag(target, 2)]
      end

      def weight_changes(held, prior) = held.zip(prior).map { |now, before| now - before }

      # nil keeps the previous weight; leading nils are flat.
      def fill_forward(positions)
        last = 0.0
        positions.map do |weight|
          last = weight.to_f unless weight.nil? || (weight.respond_to?(:nan?) && weight.nan?)
          last
        end
      end

      # Shift right by `bars`, padding the front with 0.0 (flat).
      def lag(values, bars)
        size = values.size
        return Array.new(size, 0.0) if bars >= size

        Array.new(bars, 0.0) + values.first(size - bars)
      end

      # @return [Array(Array<Float>, Array<Float>)] overnight and intraday returns per bar
      def price_legs(bars)
        closes = bars.closes
        opens  = bars.opens
        overnight = opens.each_with_index.map { |open, i| i.zero? ? 0.0 : (open / closes[i - 1]) - 1.0 }
        intraday  = closes.each_with_index.map { |close, i| (close / opens[i]) - 1.0 }
        [overnight, intraday]
      end

      def combine(held, prior, legs, costs)
        overnight, intraday = legs
        held.each_index.map do |i|
          (prior[i] * overnight[i]) + (held[i] * intraday[i]) - costs[i]
        end
      end

      # Number of bars on which the weight really changed.
      def count_trades(delta_w) = delta_w.count { |change| !change.round(TRADE_PRECISION).zero? }
    end
  end
end
