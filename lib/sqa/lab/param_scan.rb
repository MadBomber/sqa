# lib/sqa/lab/param_scan.rb
# frozen_string_literal: true

module SQA
  module Lab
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
          i = row_vals.index(row)
          j = col_vals.index(col)
          i && j ? [i, j] : nil
        end

        # Sharpe of an arbitrary cell (nil when invalid or never traded).
        def sharpe_at(row, col)
          i, j = locate(row, col)
          i ? grid[i][j] : nil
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

      module_function

      # Round span/(n-1) to the nearest {1, 2, 2.5, 5} x 10^k.
      def nice_step(span, count, integer: false)
        return integer ? 1 : 1.0 unless count >= 2 && span.to_f.finite? && span.positive?

        raw = span.to_f / (count - 1)
        return 1 if integer && raw < 1

        step = nice_candidates(raw, integer).min_by { |c| Math.log10(c / raw).abs }
        integer ? step.round : step
      end

      def nice_candidates(raw, integer)
        base = 10.0**Math.log10(raw).floor
        mantissas = integer && base < 10 ? [1.0, 2.0, 5.0, 10.0] : [1.0, 2.0, 2.5, 5.0, 10.0]
        mantissas.map { |m| m * base }
      end

      # Next nice step above `step` (used when an axis would exceed MAX_AXIS).
      def coarser(step, integer)
        bigger = nice_candidates(step.to_f, integer).select { |c| c > step * (1 + 1e-9) }.min
        bigger ||= 10.0 * (10.0**Math.log10(step.to_f).floor)
        integer ? bigger.round : bigger
      end

      # One scan axis whose cells are `current + k * step`, so the strategy's
      # current value is ALWAYS a grid cell and its neighbours sit a clean
      # multiple of a meaningful step away.
      # @return [Array<Numeric>] ascending, containing `current`
      def nice_grid(low, high, current:, count: GRID_N, integer: false, max_axis: MAX_AXIS)
        raise Error, 'nice_grid: integer axis needs an integer current value' if integer && current != current.round

        low, high = [low, high, current].minmax
        step = nice_step(high - low, count, integer: integer)
        loop do
          k_low  = (((low - current) / step.to_f) + 1e-9).floor
          k_high = (((high - current) / step.to_f) - 1e-9).ceil
          return lattice(current, step, k_low..k_high, integer) if k_high - k_low + 1 <= max_axis

          step = coarser(step, integer)
        end
      end

      def lattice(current, step, range, integer)
        range.map { |k| integer ? (current + (k * step)).round : (current + (k * step)).to_f.round(10) + 0.0 }
      end

      # Sharpe of every (row, col) combination.
      #
      # `signal` is called on the FULL bars so rolling windows are accurate;
      # `warmup` trims the P&L only. A combination that never trades is left
      # nil: a do-nothing Sharpe of 0.0 would beat every losing cell.
      #
      # @param signal [#call] (bars, row_value, col_value) -> positions
      # @param valid [#call, nil] (row_value, col_value) -> true to test the cell
      # @return [Array<Array<Float, nil>>]
      def scan(bars, row_vals, col_vals, signal:, fee:, warmup: 0, valid: nil)
        scored = bars.slice(warmup..)
        row_vals.map do |row|
          col_vals.map do |col|
            next nil if valid && !valid.call(row, col)

            cell_sharpe(scored, signal.call(bars, row, col)[warmup..], fee)
          end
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
        means = grid.each_index.map do |i|
          grid[i].each_index.map { |j| grid[i][j] && neighbourhood_mean(grid, i, j, window) }
        end
        best = best_cell(means)
        raise Error, 'param scan: no combination produced a single trade; widen the ranges' if best.nil?

        [best, means]
      end

      def neighbourhood_mean(grid, row, col, window)
        values = (-window..window).flat_map do |di|
          (-window..window).filter_map do |dj|
            i = row + di
            j = col + dj
            grid.dig(i, j) if i >= 0 && j >= 0
          end
        end
        values.sum / values.size
      end

      # Index of the largest non-nil value in a 2-D grid.
      def best_cell(grid)
        cells = grid.each_with_index.flat_map { |row, i| row.each_with_index.filter_map { |v, j| [v, [i, j]] if v } }
        cells.max_by(&:first)&.last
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

      # Add up to `count` cells beyond one end of a uniform axis, at its own step.
      def extend_axis(vals, side, count: EDGE_EXTEND, floor: nil, max_axis: MAX_AXIS)
        step  = vals[1] - vals[0]
        count = count.clamp(0, [max_axis - vals.size, 0].max)
        added = (1..count).map { |m| side == :lo ? vals.first - (m * step) : vals.last + (m * step) }
        added = added.map { |v| v.is_a?(Float) ? v.round(10) : v }
        added = added.select { |v| v >= floor } if floor
        side == :lo ? added.reverse + vals : vals + added
      end

      # The whole flow, including the single edge extension.
      # @return [Result]
      def run(bars, row_vals, col_vals, signal:, fee:, warmup: 0, valid: nil, floors: [nil, nil])
        outcome = plateau_pass(bars, row_vals, col_vals, signal: signal, fee: fee, warmup: warmup, valid: valid)
        return build(outcome, extended: false) if outcome[:edges].empty?

        outcome[:edges].each do |axis, side|
          key = axis.zero? ? :rows : :cols
          outcome[key] = extend_axis(outcome[key], side, floor: floors[axis])
        end
        retry_pass = plateau_pass(bars, outcome[:rows], outcome[:cols], signal: signal, fee: fee, warmup: warmup, valid: valid)
        build(retry_pass, extended: true)
      end

      def plateau_pass(bars, rows, cols, **)
        grid = scan(bars, rows, cols, **)
        best, means = find_plateau(grid)
        { rows: rows, cols: cols, grid: grid, means: means, best: best, edges: on_edge(best, rows.size, cols.size) }
      end

      def build(pass, extended:)
        i, j = pass[:best]
        peak = best_cell(pass[:grid])
        Result.new(row_vals: pass[:rows], col_vals: pass[:cols], grid: pass[:grid], neighbourhood: pass[:means],
                   best_index: pass[:best], best_row: pass[:rows][i], best_col: pass[:cols][j],
                   plateau_sharpe: pass[:means][i][j], cell_sharpe: pass[:grid][i][j],
                   peak_index: peak, peak_sharpe: pass[:grid].dig(*peak), edges: pass[:edges], extended: extended)
      end
    end
  end
end
