# frozen_string_literal: true

require_relative 'lab_helper'

class LabExitsTest < Minitest::Test
  Exits = SQA::Lab::Exits

  def test_requires_at_least_one_rule
    bars = LabFixtures.simple_bars([[100, 100], [100, 100]])

    assert_raises(SQA::Lab::Error) { Exits.apply([1, 1], bars) }
  end

  def test_stop_exits_then_stays_flat_until_the_signal_changes_side
    # fill at bar 1's open (100); bar 2 closes 8% under the fill
    bars = LabFixtures.simple_bars([[100, 100], [100, 99], [99, 92], [92, 95], [95, 99], [99, 99], [99, 99]])
    result = Exits.apply([1, 1, 1, 1, 0, 1, 1], bars, stop_pct: 0.05)

    assert_equal [1.0, 1.0, 0.0, 0.0, 0.0, 1.0, 1.0], result.positions
    assert_equal [:stop], result.exits.map(&:reason)
    assert_equal 2, result.exits.first.index
    assert_equal :long, result.exits.first.side
  end

  def test_take_profit_trailing_stop_and_max_bars
    bars = LabFixtures.simple_bars([[100, 100], [100, 104], [104, 112], [112, 111], [111, 111]])

    assert_equal [:take_profit], Exits.apply([1] * 5, bars, take_profit_pct: 0.10).exits.map(&:reason)
    assert_equal 2, Exits.apply([1] * 5, bars, take_profit_pct: 0.10).exits.first.index
    assert_equal [1.0, 1.0, 0.0, 0.0, 0.0], Exits.apply([1] * 5, bars, max_bars: 2).positions

    falling = LabFixtures.simple_bars([[100, 100], [100, 120], [120, 113], [113, 113]])

    assert_equal [:trailing_stop], Exits.apply([1] * 4, falling, trail_pct: 0.05).exits.map(&:reason)
  end

  def test_intrabar_trigger_uses_the_low
    bars = LabFixtures.from_rows(LabFixtures.weekdays(3).zip([[100, 100, 100, 100], [100, 101, 90, 100],
                                                              [100, 100, 100, 100]]).map(&:flatten))

    assert_empty Exits.apply([1, 1, 1], bars, stop_pct: 0.05).exits
    assert_equal [:stop], Exits.apply([1, 1, 1], bars, stop_pct: 0.05, trigger: :intrabar).exits.map(&:reason)
  end

  def test_short_side_and_cooldown_reentry
    bars = LabFixtures.simple_bars([[100, 100], [100, 107], [107, 107], [107, 107], [107, 107], [107, 107]])
    result = Exits.apply([-1] * 6, bars, stop_pct: 0.05, cooldown_bars: 2)

    assert_equal :short, result.exits.first.side
    assert_equal [-1.0, 0.0, 0.0, 0.0, -1.0, -1.0], result.positions
  end
end

class LabSignalsTest < Minitest::Test
  Signals = SQA::Lab::Signals

  def test_hysteresis_latches_between_thresholds
    values = [nil, 50, 71, 60, 40, 60]

    assert_equal [nil, nil, 1.0, nil, 0.0, nil], Signals.hysteresis(values, enter: 70, exit: 50)
    assert_equal [nil, 0.0, 0.0, 0.0, nil, 0.0], Signals.hysteresis(values, enter: 30, exit: 45, direction: :below)
    assert_equal [0.5], Signals.hysteresis([20], enter: 30, exit: 55, direction: :below, weight: 0.5)
  end

  def test_sma_cross_lines_up_with_the_bars
    bars = LabFixtures.trending_bars(120)
    positions = Signals.sma_cross(bars, fast: 5, slow: 20)

    assert_equal bars.size, positions.size
    assert_equal(19, positions.index { |p| !p.nil? })
    assert(positions.compact.all? { |p| [0.0, 1.0].include?(p) })
    assert_equal [nil] * 120, Signals.sma_cross(bars, fast: 5, slow: 500)
  end

  def test_rsi_reversion_returns_one_weight_per_bar
    bars = LabFixtures.trending_bars(200)

    assert_equal 200, Signals.rsi_reversion(bars, entry: 35, exit: 55).size
  end

  def test_breakout_only_uses_prior_bars
    bars = LabFixtures.simple_bars([[10, 10], [10, 11], [11, 12], [12, 20], [20, 5]])

    assert_equal [nil, nil, 1.0, 1.0, 0.0], Signals.breakout(bars, entry: 2, exit: 2)
    assert_equal [nil, nil, 11.0], Signals.prior_extreme([10.0, 11.0, 12.0], 2, :max)
  end

  def test_from_strategy_maps_actions_to_weights
    bars = LabFixtures.simple_bars([[10, 10], [10, 11], [11, 12], [12, 11]])
    strategy = Class.new { def self.trade(vector) = { 2 => :buy, 3 => :hold, 4 => :sell }[vector.prices.size] }

    assert_equal [nil, 1.0, nil, 0.0], Signals.from_strategy(strategy, bars, min_bars: 2)
  end
end

class LabLookaheadTest < Minitest::Test
  Lookahead = SQA::Lab::Lookahead

  def setup
    @bars = LabFixtures.trending_bars(300)
  end

  def test_causal_signal_passes
    result = Lookahead.check(@bars, signal: ->(bars) { LabFixtures.sma_signal.call(bars, 5, 20) }, warmup: 20)

    assert result.pass?
    assert_includes result.cuts, @bars.size - 1
  end

  def test_peeking_at_the_next_bar_is_a_leak
    peek = lambda do |bars|
      closes = bars.closes
      closes.each_index.map { |i| closes[i + 1] && closes[i + 1] > closes[i] ? 1.0 : 0.0 }
    end
    result = Lookahead.check(@bars, signal: peek)

    assert result.leak?
    assert_equal @bars.dates[result.leak_index], result.leak_date
  end

  def test_full_sample_normalisation_is_a_leak
    centred = ->(bars) { bars.closes.map { |c| c > bars.closes.sum / bars.size ? 1.0 : 0.0 } }

    assert Lookahead.check(@bars, signal: centred).leak?
  end

  def test_non_deterministic_signal_is_a_skip_not_a_pass
    result = Lookahead.check(@bars, signal: ->(bars) { Array.new(bars.size) { rand } })

    assert_equal :skip, result.verdict
    refute result.pass?
  end

  def test_cut_points_handle_short_histories
    assert_equal [9], Lookahead.cut_points(10, 0, 5, 42)
    assert_equal Lookahead.cut_points(300, 0, 5, 42), Lookahead.cut_points(300, 0, 5, 42)
  end
end

class LabSensitivityTest < Minitest::Test
  def test_grid_matches_the_backtest_and_finds_breakeven_cost
    bars = LabFixtures.trending_bars(600)
    test = SQA::Lab::Backtest.run(bars, LabFixtures.sma_signal.call(bars, 5, 20), fee: 0.001, warmup: 20)
    grid = SQA::Lab::Sensitivity.run(test.bars, test.positions, fee: 0.001)

    assert_in_delta test.stats.sharpe, grid.delays[0].sharpe
    assert_in_delta test.stats.sharpe, grid.fees[0.0].sharpe
    assert_operator grid.fees[0.005].annual_return, :<, grid.fees[0.0].annual_return
    assert_in_delta test.trade_stats.turnover, grid.turnover_per_year

    at_breakeven = SQA::Lab::Pnl.price(test.bars, test.positions, fee: grid.breakeven_fee).returns.sum

    assert_in_delta 0.0, at_breakeven
  end
end
