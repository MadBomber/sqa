# lib/sqa/lab/walk_forward.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Rolling walk-forward validation: re-pick the parameters in every training
    # window, apply them to the test window that follows, and stitch the test
    # windows into ONE out-of-sample series.
    #
    # Three rules keep the result honest:
    #
    # 1. Picking uses the neighbourhood mean (ParamScan.find_plateau), but the
    #    reported in-sample Sharpe is the picked cell's OWN Sharpe. A
    #    neighbourhood mean is structurally lower than its centre, so using it
    #    as the denominator would inflate the walk-forward efficiency.
    # 2. At a seam the new run's own position series takes over -- positions
    #    are cut, not reset to flat -- and the stitched series is priced once,
    #    so the cost of switching parameters is charged automatically and the
    #    per-run numbers add up to the stitched totals.
    # 3. Warm-up is skipped at the head of EVERY training window, so the runs
    #    are comparable. Test windows are not trimmed: they are already warm.
    #
    # Walk-forward efficiency (WFE) = out-of-sample Sharpe / mean in-sample
    # Sharpe. Runs whose training Sharpe is <= 0 are excluded from the mean,
    # and a mean below MIN_DENOMINATOR yields no WFE at all: dividing by a
    # weak denominator would score a never-good strategy as "efficient".
    module WalkForward
      LONG_LOOKBACK_DAYS    = 1095
      DEFAULT_LOOKBACK_DAYS = 365
      DEFAULT_STEP_DAYS     = 30
      TRAIN_MULTIPLE        = 4
      STEP_DIVISOR          = 12
      MIN_RUNS              = 3
      MAX_RUNS              = 1000
      MIN_DENOMINATOR       = 0.25

      Run = Data.define(:number, :train_start, :train_end, :test_start, :test_end, :params,
                        :train_sharpe, :test_sharpe, :test_return, :trades)

      Result = Data.define(:runs, :oos_stats, :oos_trades, :oos_returns, :oos_dates, :is_sharpe, :wfe,
                           :excluded_runs, :lookback_days, :step_days, :tail_days) do
        # Share of test windows that made money.
        def profitable_ratio = runs.empty? ? 0.0 : runs.count { |r| r.test_return.positive? }.to_f / runs.size

        # How many distinct parameter pairs the runs picked (1 = perfectly stable).
        def distinct_params = runs.map(&:params).uniq.size
      end

      module_function

      # Default (lookback_days, step_days) for a history of `total_days`.
      def default_windows(total_days)
        [LONG_LOOKBACK_DAYS, DEFAULT_LOOKBACK_DAYS].each do |lookback|
          return [lookback, DEFAULT_STEP_DAYS] if total_days >= lookback + (MIN_RUNS * DEFAULT_STEP_DAYS)
        end
        step = [DEFAULT_STEP_DAYS, total_days / STEP_DIVISOR].max
        [TRAIN_MULTIPLE * step, step]
      end

      # Bar-index windows [train_from, test_from, test_to] per run: training =
      # [train_from + warmup, test_from), test = [test_from, test_to). Test windows are contiguous, which is what lets them
      # be stitched.
      # @return [Array(Array<Array<Integer>>, Integer)] windows and unused tail days
      def windows(bars, lookback_days, step_days, warmup)
        total = bars.span_days
        count = total > lookback_days ? (total - lookback_days) / step_days : 0
        raise Error, "walk-forward: only #{count} run(s) fit in #{total} days; need #{MIN_RUNS}+" if count < MIN_RUNS
        raise Error, "walk-forward: #{count} runs exceeds #{MAX_RUNS}; use a longer step" if count > MAX_RUNS

        list = Array.new(count) { |k| run_window(bars, k, lookback_days, step_days, warmup) }
        [list, total - lookback_days - (count * step_days)]
      end

      def run_window(bars, number, lookback_days, step_days, warmup)
        train_from = bars.dates.first + (number * step_days)
        train_to   = train_from + lookback_days
        bounds     = [train_from, train_to, train_to + step_days].map { |date| bars.index_on_or_after(date) }
        train_from_index, test_from, test_to = bounds
        if test_from - (train_from_index + warmup) < 2 || test_to - test_from < 2
          raise Error, "walk-forward: run #{number + 1} has too few bars; lengthen the training window"
        end

        bounds
      end

      # @param signal [#call] (bars, row_value, col_value) -> positions
      # @return [Result]
      def run(bars, row_vals, col_vals, signal:, fee:, warmup: 0, valid: nil, lookback_days: nil, step_days: nil)
        lookback_days, step_days = default_windows(bars.span_days) unless lookback_days && step_days
        spans, tail = windows(bars, lookback_days, step_days, warmup)
        positions   = position_cache(bars, signal)
        cells       = row_vals.product(col_vals).select { |row, col| valid.nil? || valid.call(row, col) }
        picks       = spans.map { |span| pick(bars, span, cells, positions, row_vals, col_vals, fee, warmup) }

        assemble(bars, spans, picks, positions, fee, lookback_days: lookback_days, step_days: step_days, tail_days: tail)
      end

      # Signals are computed once per combination on the full history.
      def position_cache(bars, signal)
        Hash.new { |cache, (row, col)| cache[[row, col]] = Pnl.fill_forward(signal.call(bars, row, col)) }
      end

      # The plateau pick for one training window: { params:, train_sharpe: }.
      def pick(bars, span, cells, positions, row_vals, col_vals, fee, warmup)
        train = (span[0] + warmup)...span[1]
        slice = bars.slice(train)
        grid  = Array.new(row_vals.size) { Array.new(col_vals.size) }
        cells.each do |row, col|
          grid[row_vals.index(row)][col_vals.index(col)] = ParamScan.cell_sharpe(slice, positions[[row, col]][train], fee)
        end
        (i, j), = ParamScan.find_plateau(grid)
        { params: [row_vals[i], col_vals[j]], train_sharpe: grid[i][j] }
      end

      # Each run's test window, taken from that run's own winner.
      def stitch(spans, picks, positions)
        spans.each_with_index.flat_map { |(_train_from, test_from, test_to), k| positions[picks[k][:params]][test_from...test_to] }
      end

      def assemble(bars, spans, picks, positions, fee, lookback_days:, step_days:, tail_days:)
        oos_range = spans.first[1]...spans.last[2]
        oos_bars  = bars.slice(oos_range)
        pnl       = Pnl.price(oos_bars, stitch(spans, picks, positions), fee: fee)
        runs      = spans.each_with_index.map { |span, k| build_run(bars, span, picks[k], pnl, oos_range.begin, k) }
        valid, excluded = split_runs(picks.map { |p| p[:train_sharpe] })
        is_sharpe = valid.empty? ? nil : Stats.mean(valid.map { |k| picks[k][:train_sharpe] })
        stats     = Stats.summarize(pnl.returns, oos_bars.dates)

        Result.new(runs: runs, oos_stats: stats, oos_trades: Pnl.count_trades(pnl.delta_w),
                   oos_returns: pnl.returns, oos_dates: oos_bars.dates, is_sharpe: is_sharpe,
                   wfe: efficiency(stats.sharpe, is_sharpe), excluded_runs: excluded,
                   lookback_days: lookback_days, step_days: step_days, tail_days: tail_days)
      end

      # Per-run test numbers are cut out of the ONE stitched series, never re-priced.
      def build_run(bars, span, pick, pnl, offset, index)
        train_from, test_from, test_to = span
        segment = (test_from - offset)...(test_to - offset)
        returns = pnl.returns[segment]
        dates   = bars.dates

        Run.new(number: index + 1, train_start: dates[train_from], train_end: dates[test_from - 1], test_start: dates[test_from],
                test_end: dates[test_to - 1], params: pick[:params], train_sharpe: pick[:train_sharpe],
                test_sharpe: Stats.summarize(returns, dates[test_from...test_to]).sharpe,
                test_return: returns.reduce(1.0) { |level, r| level * (1.0 + r) } - 1.0,
                trades: Pnl.count_trades(pnl.delta_w[segment]))
      end

      # @return [Array(Array<Integer>, Array<Integer>)] valid run indices and excluded run numbers
      def split_runs(train_sharpes)
        valid = train_sharpes.each_index.select { |k| train_sharpes[k]&.positive? }
        [valid, train_sharpes.each_index.reject { |k| valid.include?(k) }.map { |k| k + 1 }]
      end

      def efficiency(oos_sharpe, is_sharpe)
        return nil if is_sharpe.nil? || is_sharpe < MIN_DENOMINATOR

        oos_sharpe / is_sharpe
      end
    end
  end
end
