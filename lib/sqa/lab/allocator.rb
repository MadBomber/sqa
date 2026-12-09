# lib/sqa/lab/allocator.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Capital allocation ACROSS strategies (or assets), and an honest test of it.
    #
    # An allocator is anything that answers
    #
    #   call(returns, lookback) -> { name => weight }
    #
    # where `returns` is { name => [daily returns] } for the fitting window.
    # Weights are long-only and sum to 1: shorting is expressed by a strategy's
    # own signal, never by a negative portfolio weight.
    #
    # Every built-in is deterministic, so refitting it daily causes no
    # spurious turnover. `:equal` is the default on purpose -- a fitted method
    # must earn its turnover, and .walk_forward is how it gets the chance.
    module Allocator
      BUILTIN       = %i[equal inverse_vol sharpe_weighted].freeze
      WEIGHT_GRID   = 10_000 # weights live on a 1 basis-point grid
      MIN_FIT_DAYS  = 10
      RANDOM_COUNT  = 1000

      Result = Data.define(:allocator, :lookback, :dates, :returns, :weights_history, :stats, :random,
                           :turnover_per_year)

      module_function

      # @param method [Symbol, #call] a BUILTIN name or a custom allocator
      # @param returns [Hash{String => Array<Float>}] fitting window
      # @return [Hash{String => Float}] clean weights summing to exactly 1
      def allocate(method, returns, lookback: nil)
        raw = method.respond_to?(:call) ? method.call(returns, lookback) : public_send(builtin!(method), returns)
        clean(raw, returns.keys)
      end

      def builtin!(method)
        return method if BUILTIN.include?(method)

        raise Error, "unknown allocator #{method.inspect}; use one of #{BUILTIN.join(', ')} or a callable"
      end

      def equal(returns) = returns.transform_values { 1.0 }

      # Weight each leg by 1 / volatility; equal weight when nothing varies.
      def inverse_vol(returns)
        scores = returns.transform_values do |series|
          deviation = Stats.stddev(series)
          deviation.positive? ? 1.0 / deviation : 0.0
        end
        scores.values.sum.positive? ? scores : equal(returns)
      end

      # Weight each leg by its Sharpe when positive; a losing leg gets nothing.
      # Falls back to equal weight when no leg is positive or history is short.
      def sharpe_weighted(returns)
        return equal(returns) if returns.values.first.size < MIN_FIT_DAYS

        scores = returns.transform_values { |series| [Stats.sharpe(series, 252.0), 0.0].max }
        scores.values.sum.positive? ? scores : equal(returns)
      end

      # Normalize raw weights to sum exactly 1 on a 1 bp grid (largest remainder).
      # No silent repair: a bad allocator fails loudly.
      # @raise [SQA::Lab::Error] on unknown names, negative, non-finite or all-zero weights
      def clean(raw, names)
        unknown = raw.keys - names
        raise Error, "allocator returned unknown names: #{unknown.join(', ')}" unless unknown.empty?

        weights = names.to_h { |name| [name, raw.fetch(name, 0.0).to_f] }
        raise Error, 'allocator weights must be finite and >= 0' unless weights.values.all? { |weight| weight.finite? && !weight.negative? }

        total = weights.values.sum
        raise Error, 'allocator returned all-zero weights' unless total.positive?

        round_to_grid(weights.transform_values { |weight| weight / total })
      end

      def round_to_grid(weights)
        exact = weights.transform_values { |weight| weight * WEIGHT_GRID }
        units = exact.transform_values(&:floor)
        spare = WEIGHT_GRID - units.values.sum
        exact.sort_by { |name, value| [units[name] - value, name.to_s] }.first(spare).map(&:first).each { |name| units[name] += 1 }
        units.transform_values { |count| count.to_f / WEIGHT_GRID }
      end

      # Walk-forward test of a weighting METHOD: on each day fit the weights on
      # the previous `lookback` days only, then earn that day's return with them.
      # The result is compared with random static-weight portfolios over the
      # same out-of-sample days -- a reference figure, not a pass/fail gate.
      #
      # @param returns [Hash{String => Array<Float>}] aligned daily returns, one series per leg
      # @param dates [Array<Date>] one date per day
      # @return [Result]
      def walk_forward(returns, dates, allocator: :equal, lookback: 90, random_count: RANDOM_COUNT, seed: 42)
        check_aligned!(returns, dates, lookback)
        days    = (lookback...dates.size).to_a
        history = days.map { |day| allocate(allocator, window(returns, day - lookback, day), lookback: lookback) }
        earned  = days.each_with_index.map { |day, k| history[k].sum { |name, weight| weight * returns[name][day] } }
        stats   = Stats.summarize(earned, dates[lookback..])

        Result.new(allocator: allocator.is_a?(Symbol) ? allocator : :custom, lookback: lookback,
                   dates: dates[lookback..], returns: earned, weights_history: history, stats: stats,
                   random: random_reference(returns, dates, lookback, stats, random_count, seed),
                   turnover_per_year: turnover(history, stats.periods_per_year))
      end

      def window(returns, from, upto) = returns.transform_values { |series| series[from...upto] }

      def check_aligned!(returns, dates, lookback)
        sizes = returns.values.map(&:size).uniq
        raise Error, 'allocator: every leg needs one return per date' unless sizes == [dates.size]
        raise Error, "allocator: need more than #{lookback} days of history" unless dates.size > lookback + 1
      end

      def random_reference(returns, dates, lookback, stats, count, seed)
        matrix = returns.values.map { |series| series[lookback..] }
        Benchmark.random_portfolios(matrix, dates[lookback..], strategy_return: stats.total_return,
                                                               strategy_sharpe: stats.sharpe, n: count, seed: seed)
      end

      # Sum of absolute weight changes per year: what a fitted method costs to follow.
      def turnover(history, periods_per_year)
        return 0.0 if history.size < 2

        moved = history.each_cons(2).sum { |before, after| after.sum { |name, weight| (weight - before[name]).abs } }
        moved * periods_per_year / history.size
      end
    end
  end
end
