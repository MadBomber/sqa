# frozen_string_literal: true

require_relative 'lab_helper'

class LabMcptTest < Minitest::Test
  Mcpt = SQA::Lab::Mcpt

  def setup
    @bars = LabFixtures.trending_bars(600)
    closes = @bars.closes
    # Perfect foresight: long exactly on the bars that are about to rise.
    @oracle = closes.each_index.map { |i| closes[i + 1] && closes[i + 1] > closes[i] ? 1.0 : 0.0 }
  end

  def test_foresight_is_significant_and_reproducible
    first  = Mcpt.run(closes: @bars.closes, positions: @oracle, fee: 0.0, n: 200)
    second = Mcpt.run(closes: @bars.closes, positions: @oracle, fee: 0.0, n: 200)

    assert first.significant?
    assert_in_delta 0.0, first.p_value
    assert_equal first.distribution, second.distribution
    assert_equal 200, first.permutations
  end

  def test_always_long_has_no_timing_edge
    result = Mcpt.run(closes: @bars.closes, positions: Array.new(@bars.size, 1.0), fee: 0.0, n: 200)

    refute result.significant?
  end

  def test_never_traded_is_invalid
    result = Mcpt.run(closes: @bars.closes, positions: Array.new(@bars.size, 0.0), fee: 0.001, n: 50)

    refute result.valid?
    refute result.significant?
    assert_nil result.p_value
  end

  def test_forward_returns_and_costs
    assert_equal([0.1, 0.0], Mcpt.forward_returns([100.0, 110.0]).map { |r| r.round(10) })
    assert_equal [0.01, 0.0, 0.01], Mcpt.cost_series([1.0, 1.0, 0.0], 0.01)
    assert_raises(SQA::Lab::Error) { Mcpt.run(closes: [1.0, 2.0], positions: [1.0], fee: 0.0) }
  end

  def test_histogram_counts_every_value
    histogram = Mcpt.histogram([0.0, 0.5, 1.0, 1.0], 2)

    assert_equal [1, 3], histogram[:counts]
    assert_equal 3, histogram[:edges].size
    assert_equal [1], Mcpt.histogram([2.0], 1)[:counts]
  end
end

class LabParamScanTest < Minitest::Test
  Scan = SQA::Lab::ParamScan

  def test_nice_step_rounds_to_nice_numbers
    assert_in_delta 0.25, Scan.nice_step(1.0, 5)
    assert_equal 5, Scan.nice_step(45, 10, integer: true)
    assert_equal 1, Scan.nice_step(3, 10, integer: true)
    assert_in_delta 1.0, Scan.nice_step(0, 10)
  end

  def test_nice_grid_always_contains_the_current_value
    grid = Scan.nice_grid(5, 50, current: 20, integer: true)

    assert_includes grid, 20
    assert_operator grid.size, :<=, Scan::MAX_AXIS
    assert_equal grid.sort, grid
    assert_equal 1, grid.each_cons(2).map { |a, b| b - a }.uniq.size
    assert_includes Scan.nice_grid(0.0, 1.0, current: 0.3), 0.3
    assert_raises(SQA::Lab::Error) { Scan.nice_grid(1, 9, current: 2.5, integer: true) }
  end

  def test_nice_grid_coarsens_instead_of_exceeding_the_cap
    grid = Scan.nice_grid(1, 500, current: 7, count: 400, integer: true)

    assert_operator grid.size, :<=, Scan::MAX_AXIS
    assert_includes grid, 7
  end

  def test_plateau_beats_an_isolated_peak
    grid = [[6.0, 0.0, 0.0, 0.0],
            [0.0, 0.0, 2.0, 2.0],
            [0.0, 0.0, 2.0, 2.0],
            [0.0, 0.0, 2.0, 2.0]]
    best, means = Scan.find_plateau(grid)

    assert_equal [2, 3], best
    assert_in_delta 2.0, means[2][3]
    assert_equal [0, 0], Scan.best_cell(grid)
  end

  def test_plateau_ignores_untested_cells_and_fails_when_nothing_traded
    best, means = Scan.find_plateau([[nil, 1.0], [nil, 3.0]])

    assert_equal [0, 1], best
    assert_nil means[0][0]
    assert_in_delta 2.0, means[1][1]
    assert_raises(SQA::Lab::Error) { Scan.find_plateau([[nil, nil]]) }
  end

  def test_on_edge_and_extend_axis
    assert_equal [[0, :lo], [1, :hi]], Scan.on_edge([0, 4], 3, 5)
    assert_empty Scan.on_edge([1, 2], 3, 5)
    assert_empty Scan.on_edge([0, 0], 1, 1)
    assert_equal [25, 30, 35, 40, 45, 50], Scan.extend_axis([25, 30], :hi, count: 4)
    assert_equal [5, 10, 15], Scan.extend_axis([10, 15], :lo, floor: 1)
    assert_equal 40, Scan.extend_axis((1..39).to_a, :hi).size
  end

  def test_scan_leaves_invalid_and_never_traded_cells_nil
    bars = LabFixtures.trending_bars(400)
    flat = ->(history, _row, _col) { Array.new(history.size, 0.0) }
    grid = Scan.scan(bars, [5, 10], [20, 40], signal: LabFixtures.sma_signal, fee: 0.001, warmup: 40,
                                              valid: ->(row, _col) { row < 10 })

    assert_kind_of Float, grid[0][0]
    assert_nil grid[1][0]
    assert_equal [[nil]], Scan.scan(bars, [1], [1], signal: flat, fee: 0.001)
  end

  def test_run_extends_a_border_plateau_once
    bars = LabFixtures.trending_bars(900)
    result = Scan.run(bars, [10, 20], [60, 80], signal: LabFixtures.sma_signal, fee: 0.001, warmup: 80,
                                                 floors: [1, 1], valid: ->(fast, slow) { fast < slow })

    assert result.extended
    assert_operator result.row_vals.size + result.col_vals.size, :>, 4
    assert_equal result.grid.dig(*result.best_index), result.cell_sharpe
    assert_equal result.cell_sharpe, result.sharpe_at(result.best_row, result.best_col)
    assert_nil result.locate(-1, -1)
    assert_operator result.cells_tested, :>, 4
  end
end

class LabWalkForwardTest < Minitest::Test
  WF = SQA::Lab::WalkForward

  def test_default_windows_tiers
    assert_equal [1095, 30], WF.default_windows(1185)
    assert_equal [365, 30], WF.default_windows(1184)
    assert_equal [365, 30], WF.default_windows(455)
    assert_equal [144, 36], WF.default_windows(440)
    assert_equal [120, 30], WF.default_windows(200)
  end

  def test_windows_are_contiguous_and_reject_short_history
    bars = LabFixtures.trending_bars(500)
    spans, tail = WF.windows(bars, 365, 30, 20)

    assert_operator spans.size, :>=, WF::MIN_RUNS
    assert(spans.each_cons(2).all? { |a, b| a[2] == b[1] })
    assert_operator tail, :>=, 0
    assert_raises(SQA::Lab::Error) { WF.windows(LabFixtures.trending_bars(100), 365, 30, 0) }
  end

  def test_efficiency_guards_the_denominator
    assert_in_delta 0.5, WF.efficiency(0.5, 1.0)
    assert_nil WF.efficiency(0.5, 0.2)
    assert_nil WF.efficiency(0.5, nil)
    assert_equal [[0, 2], [2, 4]], WF.split_runs([1.0, -0.5, 0.3, nil])
  end

  def test_run_stitches_one_out_of_sample_series
    bars = LabFixtures.trending_bars(900)
    result = WF.run(bars, [5, 10, 20], [40, 60, 80], signal: LabFixtures.sma_signal, fee: 0.001, warmup: 80,
                                                    lookback_days: 365, step_days: 60)

    assert_equal result.oos_dates.size, result.oos_returns.size
    assert_equal result.runs.sum(&:trades), result.oos_trades
    compounded = result.runs.reduce(1.0) { |level, run| level * (1.0 + run.test_return) } - 1.0

    assert_in_delta result.oos_stats.total_return, compounded
    assert_equal result.runs.first.test_start, result.oos_dates.first
    assert_operator result.profitable_ratio, :<=, 1.0
    assert_operator result.distinct_params, :>=, 1
    assert(result.runs.all? { |run| run.train_end < run.test_start })
  end
end

class LabBenchmarkTest < Minitest::Test
  Bench = SQA::Lab::Benchmark

  def test_buy_and_hold_is_last_over_first_close
    bars = LabFixtures.simple_bars([[100, 100], [100, 110], [110, 121]])

    assert_in_delta 0.21, Bench.buy_and_hold(bars).total_return
  end

  def test_dirichlet_weights_form_a_portfolio
    weights = Bench.dirichlet(6, 0.5, Random.new(1))

    assert_in_delta 1.0, weights.sum
    assert(weights.all? { |w| w >= 0 })
  end

  def test_gamma_mean_matches_its_shape
    rng = Random.new(3)
    draws = Array.new(4000) { Bench.gamma(2.5, rng) }

    assert_in_delta 2.5, draws.sum / draws.size, 0.15
  end

  def test_dirichlet_alpha_matches_effective_holdings
    assert_in_delta 1.0, Bench.dirichlet_alpha(nil, 10)
    assert_in_delta 1.0, Bench.dirichlet_alpha(6, 10)
    assert_in_delta 2.0 / 7.0, Bench.dirichlet_alpha(3, 10)
    assert_in_delta Bench::ALPHA_MIN, Bench.dirichlet_alpha(1, 10)
  end

  def test_percentile_and_strict_beats
    assert_in_delta 2.5, Bench.percentile([1.0, 2.0, 3.0, 4.0], 50)
    assert_in_delta 0.0, Bench.percentile([], 50)
    assert_in_delta 50.0, Bench.beats([1.0, 2.0, 2.0, 3.0], 2.0) * 2
  end

  def test_random_portfolios_ranks_a_strategy
    rng = Random.new(5)
    matrix = Array.new(4) { Array.new(300) { 0.02 * (rng.rand - 0.5) } }
    result = Bench.random_portfolios(matrix, LabFixtures.weekdays(300), strategy_return: 10.0,
                                                                     strategy_sharpe: -99.0, n: 50, held: 2)

    assert_equal 50, result.count
    assert_in_delta 100.0, result.beats_return_pct
    assert_in_delta 0.0, result.beats_sharpe_pct
    assert_operator result.p5_return, :<=, result.p95_return
  end
end

class LabRegimesTest < Minitest::Test
  def test_buckets_cover_years_trend_and_volatility
    bars = LabFixtures.trending_bars(700)
    returns = SQA::Lab::Benchmark.buy_and_hold(bars).then { SQA::Lab::Pnl.price(bars, Array.new(700, 1.0), fee: 0.0).returns }
    buckets = SQA::Lab::Regimes.analyze(returns, bars)

    assert_equal ['By Year', 'Trend', 'Volatility'], buckets.map(&:group).uniq
    assert_in_delta 1.0, buckets.select { |b| b.group == 'By Year' }.sum(&:time_share)
    assert_equal [nil, nil, 2.0, 3.0], SQA::Lab::Regimes.rolling([1.0, 2.0, 3.0, 4.0], 3) { |s| s[1] }
  end
end
