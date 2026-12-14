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

      # How many permutations, from which seed, annualized how.
      Settings = Data.define(:n, :seed, :periods_per_year) do
        def self.from(options) = new(n: DEFAULT_PERMUTATIONS, seed: 42, periods_per_year: 252.0, **options)

        # The result of a strategy that never traded: nothing to test.
        def untestable = Result.new(actual: nil, p_value: nil, distribution: [], permutations: 0, seed: seed)
      end

      # Scores one return ordering against the fixed positions and costs.
      Scorer = Data.define(:sized, :costs, :periods_per_year) do
        def sharpe(returns) = Mcpt.sharpe(sized, costs, returns, periods_per_year)
      end

      module_function

      # @param closes [Array<Float>]
      # @param positions [Array<Numeric, nil>] target weight per bar (same length)
      # @param fee [Float] per-side cost -- required, never defaulted to 0
      # @param options [Hash] n: [Integer] permutations (DEFAULT_PERMUTATIONS),
      #   seed: [Integer] RNG seed, so a p-value is reproducible (42),
      #   periods_per_year: [Float] (252.0)
      # @return [Result]
      def run(closes:, positions:, fee:, **options)
        raise Error, 'mcpt: closes and positions differ in length' unless closes.size == positions.size

        settings = Settings.from(options)
        sized    = Pnl.fill_forward(positions)
        scorer   = Scorer.new(sized: sized, costs: cost_series(sized, fee), periods_per_year: settings.periods_per_year)
        forward  = forward_returns(closes)
        actual   = scorer.sharpe(forward)
        return settings.untestable if actual.nil?

        permute(scorer, forward, actual, settings)
      end

      # Score `settings.n` shuffles of the forward returns against the actual Sharpe.
      def permute(scorer, forward, actual, settings)
        count = settings.n
        rng   = Random.new(settings.seed)
        dist  = Array.new(count) { scorer.sharpe(forward.shuffle(random: rng)) || 0.0 }
        Result.new(actual: actual, p_value: dist.count { |s| s >= actual }.to_f / count,
                   distribution: dist, permutations: count, seed: settings.seed)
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
      # Sums run left to right on purpose: Array#sum's compensated summation
      # would shift p-values in the last digits.
      def sharpe(sized, costs, returns, periods_per_year)
        annualized_sharpe(sized.each_index.map { |i| (sized[i] * returns[i]) - costs[i] }, periods_per_year)
      end

      # Annualized Sharpe of per-bar `values`; nil when there is no variance.
      def annualized_sharpe(values, periods_per_year)
        count    = values.size
        mean     = values.reduce(0.0, :+) / count
        variance = (values.reduce(0.0) { |total, value| total + (value * value) } / count) - (mean * mean)
        variance > 1e-18 ? mean / Math.sqrt(variance) * Math.sqrt(periods_per_year) : nil
      end

      def histogram(values, bins)
        return { edges: [], counts: [] } if values.empty?

        low, high = histogram_range(values)
        width = (high - low) / bins
        { edges: Array.new(bins + 1) { |i| low + (i * width) }, counts: bin_counts(values, low, width, bins) }
      end

      # The min and max of `values`, widened by 0.5 each way when they are equal.
      def histogram_range(values)
        low, high = values.minmax
        high == low ? [low - 0.5, high + 0.5] : [low, high]
      end

      def bin_counts(values, low, width, bins)
        counts = Array.new(bins, 0)
        values.each { |v| counts[[((v - low) / width).floor, bins - 1].min] += 1 }
        counts
      end
    end
  end
end
