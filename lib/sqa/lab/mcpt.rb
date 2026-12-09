# lib/sqa/lab/mcpt.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Monte Carlo Permutation Test for strategy edge.
    #
    # Null hypothesis: the bars this strategy chose to be invested in are no
    # better than bars chosen at random. The forward-return series is shuffled
    # `n` times while the POSITION series stays fixed, so turnover -- and with
    # it the cost drag -- is identical in every permutation. (Shuffling the
    # positions instead multiplies the number of trades, buries every
    # permutation in fees and makes any strategy look significant.)
    #
    # p-value = fraction of permuted Sharpes >= the actual Sharpe.
    #
    # The actual Sharpe here is scored close-to-close on the same basis as the
    # permutations, so it need not equal the backtest's own Sharpe.
    module Mcpt
      DEFAULT_PERMUTATIONS = 2000
      MIN_PERMUTATIONS     = 1000
      ALPHA                = 0.05
      HISTOGRAM_BINS       = 30

      Result = Data.define(:actual, :p_value, :distribution, :permutations, :seed) do
        # False when the strategy never traded (no Sharpe to test).
        def valid? = !p_value.nil?

        def significant?(alpha = ALPHA) = valid? && p_value < alpha

        # @return [Hash] { edges:, counts: } of the permuted Sharpe distribution
        def histogram(bins = HISTOGRAM_BINS) = Mcpt.histogram(distribution, bins)
      end

      module_function

      # @param closes [Array<Float>]
      # @param positions [Array<Numeric, nil>] target weight per bar (same length)
      # @param fee [Float] per-side cost -- required, never defaulted to 0
      # @param n [Integer] permutations
      # @param seed [Integer] RNG seed, so a p-value is reproducible
      # @param periods_per_year [Float]
      # @return [Result]
      def run(closes:, positions:, fee:, n: DEFAULT_PERMUTATIONS, seed: 42, periods_per_year: 252.0)
        raise Error, 'mcpt: closes and positions differ in length' unless closes.size == positions.size

        sized   = Pnl.fill_forward(positions)
        costs   = cost_series(sized, fee)
        forward = forward_returns(closes)
        actual  = sharpe(sized, costs, forward, periods_per_year)
        return Result.new(actual: nil, p_value: nil, distribution: [], permutations: 0, seed: seed) if actual.nil?

        rng  = Random.new(seed)
        dist = Array.new(n) { sharpe(sized, costs, forward.shuffle(random: rng), periods_per_year) || 0.0 }
        Result.new(actual: actual, p_value: dist.count { |s| s >= actual }.to_f / n,
                   distribution: dist, permutations: n, seed: seed)
      end

      # Return earned by holding from bar t's close to bar t+1's close.
      def forward_returns(closes)
        closes.each_cons(2).map { |now, nxt| (nxt / now) - 1.0 } << 0.0
      end

      def cost_series(sized, fee)
        previous = 0.0
        sized.map do |weight|
          cost = (weight - previous).abs * fee
          previous = weight
          cost
        end
      end

      # Annualized Sharpe of sized * returns - costs; nil when there is no variance.
      def sharpe(sized, costs, returns, periods_per_year)
        count = sized.size
        total = 0.0
        squares = 0.0
        count.times do |i|
          value = (sized[i] * returns[i]) - costs[i]
          total += value
          squares += value * value
        end
        mean = total / count
        variance = (squares / count) - (mean * mean)
        variance > 1e-18 ? mean / Math.sqrt(variance) * Math.sqrt(periods_per_year) : nil
      end

      def histogram(values, bins)
        return { edges: [], counts: [] } if values.empty?

        low, high = values.minmax
        if high == low
          low -= 0.5
          high += 0.5
        end
        width  = (high - low) / bins
        counts = Array.new(bins, 0)
        values.each { |v| counts[[((v - low) / width).floor, bins - 1].min] += 1 }
        { edges: Array.new(bins + 1) { |i| low + (i * width) }, counts: counts }
      end
    end
  end
end
