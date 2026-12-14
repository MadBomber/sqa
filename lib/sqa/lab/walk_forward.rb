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

      # Training-window length and re-pick interval, in calendar days.
      Schedule = Data.define(:lookback_days, :step_days) do
        # The given windows, or the defaults for the bars' history unless both are given.
        def self.for(bars, lookback_days: nil, step_days: nil)
          return new(lookback_days: lookback_days, step_days: step_days) if lookback_days && step_days

          new(*WalkForward.default_windows(bars.span_days))
        end
      end

      # What every run of a walk-forward pass shares: the bars, the grid, the
      # cached positions of every valid cell and the scan settings.
      Search = Data.define(:bars, :row_vals, :col_vals, :cells, :positions, :setup) do
        # The plateau pick for one training window: { params:, train_sharpe: }.
        def pick(span)
          train = (span[0] + setup.warmup)...span[1]
          grid  = train_grid(train)
          (row_index, col_index), = ParamScan.find_plateau(grid)
          { params: [row_vals[row_index], col_vals[col_index]], train_sharpe: grid[row_index][col_index] }
        end

        # Sharpe of every valid cell over the `train` bar range (nil elsewhere).
        def train_grid(train)
          slice = bars.slice(train)
          grid  = blank_grid
          cells.each { |row, col| grid[row_vals.index(row)][col_vals.index(col)] = cell_sharpe(slice, train, row, col) }
          grid
        end

        def blank_grid = Array.new(row_vals.size) { Array.new(col_vals.size) }

        # Sharpe of one cell over the `train` range, priced on its `slice` of bars.
        def cell_sharpe(slice, train, row, col) = ParamScan.cell_sharpe(slice, positions[[row, col]][train], setup.fee)

        # Each run's test window, taken from that run's own winner.
        def stitch(spans, picks)
          spans.each_with_index.flat_map { |(_train_from, test_from, test_to), k| positions[picks[k][:params]][test_from...test_to] }
        end

        # The stitched test windows priced once, as ONE out-of-sample series.
        def price_out_of_sample(spans, picks)
          range    = WalkForward.oos_range(spans)
          oos_bars = bars.slice(range)
          pnl      = Pnl.price(oos_bars, stitch(spans, picks), fee: setup.fee)
          Stitched.new(dates: bars.dates, oos_dates: oos_bars.dates, offset: range.begin, pnl: pnl)
        end
      end

      # The priced out-of-sample series and where it starts on the full bars.
      Stitched = Data.define(:dates, :oos_dates, :pnl, :offset) do
        def returns = pnl.returns
        def stats = Stats.summarize(returns, oos_dates)

        # @param fields [Hash] is_sharpe:, excluded_runs:, lookback_days:, step_days:, tail_days:
        # @return [Result]
        def result(spans, picks, **fields)
          oos_stats = stats
          Result.new(runs: runs(spans, picks), oos_stats: oos_stats, oos_trades: Pnl.count_trades(pnl.delta_w),
                     oos_returns: returns, oos_dates: oos_dates,
                     wfe: WalkForward.efficiency(oos_stats.sharpe, fields[:is_sharpe]), **fields)
        end

        def runs(spans, picks) = spans.each_with_index.map { |span, k| run_for(span, picks[k], k + 1) }

        # Per-run test numbers are cut out of the ONE stitched series, never re-priced.
        def run_for(span, pick, number)
          train_from, test_from, test_to = span
          Run.new(number: number, params: pick[:params], train_sharpe: pick[:train_sharpe],
                  **window_dates(train_from, test_from, test_to), **test_numbers(test_from, test_to))
        end

        def window_dates(train_from, test_from, test_to)
          { train_start: dates[train_from], train_end: dates[test_from - 1],
            test_start: dates[test_from], test_end: dates[test_to - 1] }
        end

        # Positions of bars [test_from, test_to) within the stitched series.
        def segment(test_from, test_to) = (test_from - offset)...(test_to - offset)

        # Sharpe, return and trades of the test window [test_from, test_to).
        def test_numbers(test_from, test_to)
          segment = segment(test_from, test_to)
          slice   = returns[segment]
          { test_sharpe: Stats.summarize(slice, dates[test_from...test_to]).sharpe,
            test_return: WalkForward.compound(slice), trades: Pnl.count_trades(pnl.delta_w[segment]) }
        end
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

      # @param options [Hash] the scan settings (signal: [#call] (bars, row_value, col_value) -> positions,
      #   fee:, warmup: (0), valid: (nil)) plus lookback_days: and step_days: (nil = defaults for the history)
      # @return [Result]
      def run(bars, row_vals, col_vals, **options)
        schedule = Schedule.for(bars, **options.slice(:lookback_days, :step_days))
        setup    = ScanSetup.from(options.except(:lookback_days, :step_days))
        spans, tail = windows(bars, schedule.lookback_days, schedule.step_days, setup.warmup)
        search = search_for(bars, row_vals, col_vals, setup)
        assemble(search, spans, spans.map { |span| search.pick(span) }, schedule, tail)
      end

      def search_for(bars, row_vals, col_vals, setup)
        Search.new(bars: bars, row_vals: row_vals, col_vals: col_vals, setup: setup,
                   cells: row_vals.product(col_vals).select { |row, col| setup.tests?(row, col) },
                   positions: position_cache(bars, setup.signal))
      end

      # Bars covered by the stitched test windows.
      def oos_range(spans) = spans.first[1]...spans.last[2]

      # Compounded total of per-bar returns.
      def compound(returns) = returns.reduce(1.0) { |level, r| level * (1.0 + r) } - 1.0

      # Signals are computed once per combination on the full history.
      def position_cache(bars, signal)
        Hash.new { |cache, (row, col)| cache[[row, col]] = Pnl.fill_forward(signal.call(bars, row, col)) }
      end

      def assemble(search, spans, picks, schedule, tail)
        is_sharpe, excluded = in_sample_sharpe(picks)
        search.price_out_of_sample(spans, picks)
              .result(spans, picks, is_sharpe: is_sharpe, excluded_runs: excluded, tail_days: tail, **schedule.to_h)
      end

      # @return [Array(Float, Array<Integer>)] mean training Sharpe of the valid runs
      #   (nil when none is valid) and the excluded run numbers
      def in_sample_sharpe(picks)
        sharpes = picks.map { |pick| pick[:train_sharpe] }
        valid, excluded = split_runs(sharpes)
        [valid.empty? ? nil : Stats.mean(valid.map { |k| sharpes[k] }), excluded]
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
