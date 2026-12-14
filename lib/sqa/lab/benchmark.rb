# lib/sqa/lab/benchmark.rb
# frozen_string_literal: true

module SQA
  module Lab
    # What a strategy has to beat.
    #
    # * buy_and_hold: the instrument itself, bought at the first close, no fees.
    # * random_portfolios: for multi-asset strategies, `n` random constant-mix
    #   portfolios over the same universe -- "beats N%" of them is a far more
    #   honest headline than a return figure on its own.
    module Benchmark
      RandomResult = Data.define(:count, :alpha, :median_return, :p5_return, :p95_return, :median_sharpe,
                                 :beats_return_pct, :beats_sharpe_pct)

      # What .random_portfolios compares against, and how it draws.
      RandomRequest = Data.define(:strategy_return, :strategy_sharpe, :n, :seed, :held) do
        def self.from(options) = new(n: 1000, seed: 42, held: nil, **options)
      end

      ALPHA_MIN = 1e-4

      module_function

      # @param bars [Bars]
      # @return [Stats::Summary] buy-and-hold over the same bars
      def buy_and_hold(bars)
        closes  = bars.closes
        returns = closes.each_with_index.map { |close, i| i.zero? ? 0.0 : (close / closes[i - 1]) - 1.0 }
        Stats.summarize(returns, bars.dates)
      end

      # Compare a strategy with `n` random long-only portfolios.
      #
      # @param returns_matrix [Array<Array<Float>>] one return series per asset
      # @param dates [Array<Date>] one date per bar
      # @param options [Hash] strategy_return: [Float] strategy total return (required),
      #   strategy_sharpe: [Float] (required), n: (1000), seed: (42),
      #   held: [Numeric, nil] the strategy's typical number of names; sets how
      #   concentrated the random portfolios are. nil = uniform on the simplex.
      # @return [RandomResult]
      def random_portfolios(returns_matrix, dates, **options)
        request = RandomRequest.from(options)
        assets  = returns_matrix.size
        alpha   = dirichlet_alpha(request.held, assets)
        rng     = Random.new(request.seed)
        stats   = Array.new(request.n) { Stats.summarize(mix(returns_matrix, dirichlet(assets, alpha, rng)), dates) }
        summarize_random(stats, alpha, request)
      end

      def summarize_random(stats, alpha, request)
        totals  = stats.map(&:total_return).sort
        sharpes = stats.map(&:sharpe).sort
        RandomResult.new(count: stats.size, alpha: alpha, **return_percentiles(totals),
                         median_sharpe: percentile(sharpes, 50),
                         beats_return_pct: beats(totals, request.strategy_return),
                         beats_sharpe_pct: beats(sharpes, request.strategy_sharpe))
      end

      def return_percentiles(totals)
        { median_return: percentile(totals, 50), p5_return: percentile(totals, 5), p95_return: percentile(totals, 95) }
      end

      # Strictly-less-than: a tie is not a win.
      def beats(sorted, value) = sorted.count { |v| v < value } * 100.0 / sorted.size

      # Per-bar return of a constant-mix portfolio rebalanced every bar.
      def mix(returns_matrix, weights)
        bars = returns_matrix.first.size
        Array.new(bars) { |bar| weighted_return(returns_matrix, weights, bar) }
      end

      def weighted_return(returns_matrix, weights, bar)
        weights.each_with_index.sum { |weight, asset| weight * returns_matrix[asset][bar].to_f }
      end

      # Symmetric Dirichlet concentration whose expected effective holdings
      # (1 / E[sum of squared weights]) equal `held` out of `assets` names.
      def dirichlet_alpha(held, assets)
        return 1.0 if held.nil? || held >= (assets + 1) / 2.0

        [(held - 1.0) / (assets - held), ALPHA_MIN].max
      end

      # One draw from a symmetric Dirichlet: normalized Gamma(alpha, 1) variates.
      def dirichlet(size, alpha, rng)
        draws = Array.new(size) { gamma(alpha, rng) }
        total = draws.sum
        total.positive? ? draws.map { |d| d / total } : Array.new(size, 1.0 / size)
      end

      # Gamma(shape, 1) by Marsaglia & Tsang; shapes below 1 use the boost
      # Gamma(a) = Gamma(a + 1) * U^(1/a).
      def gamma(shape, rng)
        return gamma(shape + 1.0, rng) * (rng.rand**(1.0 / shape)) if shape < 1.0

        d = shape - (1.0 / 3.0)
        c = 1.0 / Math.sqrt(9.0 * d)
        loop do
          normal = standard_normal(rng)
          v = (1.0 + (c * normal))**3
          next unless v.positive?
          return d * v if Math.log(1.0 - rng.rand) < (0.5 * normal * normal) + d - (d * v) + (d * Math.log(v))
        end
      end

      # Box-Muller.
      def standard_normal(rng)
        Math.sqrt(-2.0 * Math.log(1.0 - rng.rand)) * Math.cos(2.0 * Math::PI * rng.rand)
      end

      # Linear-interpolated percentile of an ascending array.
      def percentile(sorted, pct)
        return 0.0 if sorted.empty?

        rank  = (pct / 100.0) * (sorted.size - 1)
        lower = sorted[rank.floor]
        lower + ((sorted[rank.ceil] - lower) * (rank - rank.floor))
      end
    end
  end
end
