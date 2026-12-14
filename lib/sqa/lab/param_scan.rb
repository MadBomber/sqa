# lib/sqa/lab/param_scan.rb
# frozen_string_literal: true

module SQA
  module Lab
    # The settings every scan cell is priced with: the signal, the per-side
    # cost, the warm-up bars to skip and an optional cell filter.
    ScanSetup = Data.define(:signal, :fee, :warmup, :valid) do
      # @param options [Hash] signal:, fee: (required), warmup: (0), valid: (nil)
      def self.from(options) = new(warmup: 0, valid: nil, **options)

      # True when the (row, col) combination should be tested at all.
      def tests?(row, col) = valid.nil? || valid.call(row, col)

      # Positions of one combination on the full bars, trimmed of warm-up.
      def positions(bars, row, col) = signal.call(bars, row, col)[warmup..]

      # Lab::Backtest of `positions` with this cost and warm-up.
      def backtest(bars, positions) = Backtest.run(bars, positions, fee: fee, warmup: warmup)
    end

    # Two-dimensional parameter scan that picks a PLATEAU, not a peak.
    #
    # The best single cell of a Sharpe grid is usually a fluke. The cell whose
    # whole neighbourhood is good is the one likely to survive contact with new
    # data, so cells are ranked by the mean Sharpe of their 3x3 neighbourhood.
    #
    # Canonical flow (see .run):
    #   nice_grid -> scan -> find_plateau -> (plateau on a border? extend that
    #   axis once and rescan) -> Result
    module ParamScan
      MAX_AXIS    = 40 # hard cap on cells per axis
      GRID_N      = 15 # target cells per axis: 100-400 combinations
      EDGE_EXTEND = 5  # cells added when the plateau sits on a border

      Result = Data.define(:row_vals, :col_vals, :grid, :neighbourhood, :best_index, :best_row, :best_col,
                           :plateau_sharpe, :cell_sharpe, :peak_index, :peak_sharpe, :edges, :extended) do
        # Location of a parameter pair on the grid, or nil when it is off the lattice.
        def locate(row, col)
          row_index = row_vals.index(row)
          col_index = col_vals.index(col)
          row_index && col_index ? [row_index, col_index] : nil
        end

        # Sharpe of an arbitrary cell (nil when invalid or never traded).
        def sharpe_at(row, col)
          cell = locate(row, col)
          cell && grid.dig(*cell)
        end

        # How much of the single best cell's Sharpe survives in its neighbourhood.
        # Near 1.0 = a broad plateau; near 0 = an isolated spike.
        def peak_robustness
          return nil unless peak_sharpe&.positive?

          neighbourhood.dig(*peak_index).to_f / peak_sharpe
        end

        # True when the plateau is still on a border after the one extension.
        def on_edge? = !edges.empty?

        def cells_tested = grid.flatten.compact.size
      end

      # Whether an axis holds integers or reals.
      AxisKind = Data.define(:integer) do
        def self.from(options) = new(integer: false, **options)

        def scale = integer ? IntegerScale : RealScale
      end

      # The shape of one axis built by .nice_grid.
      GridOptions = Data.define(:count, :integer, :max_axis) do
        def self.from(options) = new(count: GRID_N, integer: false, max_axis: MAX_AXIS, **options)

        def scale = integer ? IntegerScale : RealScale
      end

      # A real-valued axis: any {1, 2, 2.5, 5} x 10^k step, values kept as Floats.
      module RealScale
        module_function

        def unit = 1.0
        def min_step = 0.0
        def mantissas(_base) = [1.0, 2.0, 2.5, 5.0, 10.0]
        def round(step) = step
        def value(number) = number.to_f.round(10) + 0.0
        def check_current!(_current) = nil
      end

      # An integer axis (bar counts, periods): whole steps of at least 1, and
      # no 2.5 mantissa below 10.
      module IntegerScale
        module_function

        def unit = 1
        def min_step = 1
        def mantissas(base) = base < 10 ? [1.0, 2.0, 5.0, 10.0] : RealScale.mantissas(base)
        def round(step) = step.round
        def value(number) = number.round

        def check_current!(current)
          raise Error, 'nice_grid: integer axis needs an integer current value' unless current == current.round
        end
      end

      # The two ends of an axis, for .extend_axis.
      module LowEdge
        module_function

        def direction = -1
        def anchor(vals) = vals.first
        def join(vals, added) = added.reverse + vals
      end

      module HighEdge
        module_function

        def direction = 1
        def anchor(vals) = vals.last
        def join(vals, added) = vals + added
      end

      EDGES = { lo: LowEdge, hi: HighEdge }.freeze

      module_function

      # Round span/(n-1) to the nearest {1, 2, 2.5, 5} x 10^k.
      # @param options [Hash] integer: (false) -- a whole-number step of at least 1
      def nice_step(span, count, **options) = step_for(span, count, AxisKind.from(options).scale)

      # .nice_step on a given scale (RealScale or IntegerScale).
      def step_for(span, count, scale)
        return scale.unit unless spreadable?(span, count)

        raw = span.to_f / (count - 1)
        return scale.unit if raw < scale.min_step

        scale.round(nice_candidates(raw, scale).min_by { |candidate| Math.log10(candidate / raw).abs })
      end

      # True when `count` cells can be spread over a positive, finite `span`.
      def spreadable?(span, count) = count >= 2 && span.to_f.finite? && span.positive?

      def nice_candidates(raw, scale)
        base = 10.0**Math.log10(raw).floor
        scale.mantissas(base).map { |mantissa| mantissa * base }
      end

      # Next nice step above `step` (used when an axis would exceed MAX_AXIS).
      def coarser(step, scale)
        bigger = nice_candidates(step.to_f, scale).select { |candidate| candidate > step * (1 + 1e-9) }.min
        scale.round(bigger || next_decade(step))
      end

      # The power of ten above `step`'s decade.
      def next_decade(step) = 10.0 * (10.0**Math.log10(step.to_f).floor)

      # One scan axis whose cells are `current + k * step`, so the strategy's
      # current value is ALWAYS a grid cell and its neighbours sit a clean
      # multiple of a meaningful step away.
      # @param options [Hash] count: (GRID_N), integer: (false), max_axis: (MAX_AXIS)
      # @return [Array<Numeric>] ascending, containing `current`
      def nice_grid(low, high, current:, **options)
        settings = GridOptions.from(options)
        scale    = settings.scale
        scale.check_current!(current)
        low, high = [low, high, current].minmax
        step = step_for(high - low, settings.count, scale)
        step = coarser(step, scale) while step_range(low, high, current, step).size > settings.max_axis
        lattice(current, step, step_range(low, high, current, step), scale)
      end

      # Multiples k of `step` (relative to `current`) that cover [low, high].
      def step_range(low, high, current, step)
        k_low  = (((low - current) / step.to_f) + 1e-9).floor
        k_high = (((high - current) / step.to_f) - 1e-9).ceil
        k_low..k_high
      end

      def lattice(current, step, range, scale)
        range.map { |k| scale.value(current + (k * step)) }
      end

      # Sharpe of every (row, col) combination.
      #
      # `signal` is called on the FULL bars so rolling windows are accurate;
      # `warmup` trims the P&L only. A combination that never trades is left
      # nil: a do-nothing Sharpe of 0.0 would beat every losing cell.
      #
      # @param setup [Hash] signal: [#call] (bars, row_value, col_value) -> positions,
      #   fee:, warmup: (0), valid: [#call, nil] (row_value, col_value) -> true to test the cell
      # @return [Array<Array<Float, nil>>]
      def scan(bars, row_vals, col_vals, **setup)
        settings = ScanSetup.from(setup)
        scored   = bars.slice(settings.warmup..)
        row_vals.map { |row| scan_row(bars, scored, row, col_vals, settings) }
      end

      def scan_row(bars, scored, row, col_vals, settings)
        col_vals.map do |col|
          settings.tests?(row, col) ? cell_sharpe(scored, settings.positions(bars, row, col), settings.fee) : nil
        end
      end

      def cell_sharpe(scored, positions, fee)
        pnl = Pnl.price(scored, positions, fee: fee)
        return nil if Pnl.count_trades(pnl.delta_w).zero?

        Stats.summarize(pnl.returns, scored.dates).sharpe
      end

      # @return [Array(Array(Integer, Integer), Array<Array<Float, nil>>)]
      #   the plateau cell and the grid of neighbourhood means
      def find_plateau(grid, window: 1)
        means = grid.each_index.map { |row| neighbourhood_row(grid, row, window) }
        best  = best_cell(means)
        raise Error, 'param scan: no combination produced a single trade; widen the ranges' if best.nil?

        [best, means]
      end

      def neighbourhood_row(grid, row, window)
        cells = grid[row]
        cells.each_index.map { |col| cells[col] && neighbourhood_mean(grid, row, col, window) }
      end

      def neighbourhood_mean(grid, row, col, window)
        offsets = (-window..window).to_a
        values  = offsets.product(offsets).filter_map { |down, across| cell_at(grid, row + down, col + across) }
        values.sum / values.size
      end

      # A grid value, nil off the grid (negative indices do not wrap around).
      def cell_at(grid, row, col) = row >= 0 && col >= 0 ? grid.dig(row, col) : nil

      # Index of the largest non-nil value in a 2-D grid.
      def best_cell(grid)
        cells = grid.each_with_index.flat_map { |values, row| indexed_values(values, row) }
        cells.max_by(&:first)&.last
      end

      # [[value, [row, col]], ...] for the non-nil values of one grid row.
      def indexed_values(values, row)
        values.each_with_index.filter_map { |value, col| [value, [row, col]] if value }
      end

      # Which borders the plateau cell sits on: [[axis, :lo | :hi], ...].
      # A border plateau was measured on a truncated neighbourhood and the real
      # optimum may lie outside the scanned range.
      def on_edge(best_index, rows, cols)
        [rows, cols].each_with_index.flat_map do |length, axis|
          next [] if length < 2

          position = best_index[axis]
          [([axis, :lo] if position.zero?), ([axis, :hi] if position == length - 1)].compact
        end
      end

      # Add up to `count` cells beyond one end (side :lo or :hi) of a uniform axis, at its own step.
      def extend_axis(vals, side, count: EDGE_EXTEND, floor: nil, max_axis: MAX_AXIS)
        edge  = EDGES.fetch(side)
        added = axis_extension(vals, edge, count.clamp(0, [max_axis - vals.size, 0].max))
        added = added.select { |value| value >= floor } if floor
        edge.join(vals, added)
      end

      # The `count` values beyond `edge`, nearest first.
      def axis_extension(vals, edge, count)
        step  = (vals[1] - vals[0]) * edge.direction
        start = edge.anchor(vals)
        (1..count).map { |multiple| tidy(start + (multiple * step)) }
      end

      def tidy(value) = value.is_a?(Float) ? value.round(10) : value

      # The whole flow, including the single edge extension.
      # @param floors [Array(Numeric, Numeric)] lowest allowed row / col value when extending
      # @param setup [Hash] see .scan
      # @return [Result]
      def run(bars, row_vals, col_vals, floors: [nil, nil], **setup)
        outcome = plateau_pass(bars, row_vals, col_vals, setup)
        return build(outcome, extended: false) if outcome[:edges].empty?

        build(plateau_pass(bars, *extended_axes(outcome, floors), setup), extended: true)
      end

      # Row and column values with every border the plateau touched extended once.
      def extended_axes(outcome, floors)
        axes = [outcome[:rows], outcome[:cols]]
        outcome[:edges].each { |axis, side| axes[axis] = extend_axis(axes[axis], side, floor: floors[axis]) }
        axes
      end

      def plateau_pass(bars, rows, cols, setup)
        grid = scan(bars, rows, cols, **setup)
        best, means = find_plateau(grid)
        { rows: rows, cols: cols, grid: grid, means: means, best: best, edges: on_edge(best, rows.size, cols.size) }
      end

      def build(pass, extended:)
        grid  = pass[:grid]
        best  = pass[:best]
        peak  = best_cell(grid)
        means = pass[:means]
        row_index, col_index = best
        Result.new(row_vals: pass[:rows], col_vals: pass[:cols], grid: grid, neighbourhood: means,
                   best_index: best, best_row: pass[:rows][row_index], best_col: pass[:cols][col_index],
                   plateau_sharpe: means.dig(*best), cell_sharpe: grid.dig(*best),
                   peak_index: peak, peak_sharpe: grid.dig(*peak), edges: pass[:edges], extended: extended)
      end
    end
  end
end
