# frozen_string_literal: true

require_relative 'lab_helper'

class LabBarsTest < Minitest::Test
  def test_build_parses_dates_and_defaults_missing_columns_to_close
    bars = SQA::Lab::Bars.build(dates: %w[2024-01-02 2024-01-03], closes: [10, 11])

    assert_equal Date.new(2024, 1, 2), bars.dates.first
    assert_equal [10.0, 11.0], bars.opens
    assert_equal 1, bars.span_days
  end

  def test_validate_rejects_unsorted_dates_and_bad_prices
    assert_raises(SQA::Lab::Error) { SQA::Lab::Bars.build(dates: %w[2024-01-03 2024-01-02], closes: [10, 11]) }
    assert_raises(SQA::Lab::Error) { SQA::Lab::Bars.build(dates: %w[2024-01-02 2024-01-03], closes: [10, 0]) }
    assert_raises(SQA::Lab::Error) { SQA::Lab::Bars.build(dates: %w[2024-01-02], closes: [10]) }
  end

  def test_rebase_puts_opens_on_the_adjusted_basis
    assert_equal [50.0, 22.0], SQA::Lab::Bars.rebase([100.0, 22.0], [100.0, 20.0], [50.0, 20.0])
  end

  def test_from_frame_reads_sqa_price_columns
    frame = SQA::DataFrame::Table.new({
      'timestamp' => %w[2024-01-02 2024-01-03], 'open_price' => [100.0, 104.0], 'high_price' => [102.0, 106.0],
      'low_price' => [99.0, 103.0], 'close_price' => [100.0, 104.0], 'adj_close_price' => [50.0, 52.0],
      'volume' => [1000, 1200]
    })
    bars = SQA::Lab::Bars.from_frame(frame)

    assert_equal [50.0, 52.0], bars.closes
    assert_equal [50.0, 52.0], bars.opens
    assert_equal [51.0, 53.0], bars.highs
  end

  def test_slice_and_index_on_or_after
    bars = LabFixtures.simple_bars([[10, 10], [10, 11], [11, 12], [12, 13]])

    assert_equal 2, bars.slice(1...3).size
    assert_equal 1, bars.index_on_or_after(bars.dates[1])
    assert_equal 4, bars.index_on_or_after(bars.dates.last + 30)
  end
end

class LabCostsTest < Minitest::Test
  def test_default_is_never_zero
    assert_in_delta 0.001, SQA::Lab::Costs.resolve
    assert_in_delta 0.0005, SQA::Lab::Costs.resolve(nil, market: :us_etf)
    assert_in_delta 0.002, SQA::Lab::Costs.resolve(0.002)
  end

  def test_zero_fee_is_allowed_but_warned
    assert_in_delta 0.0, SQA::Lab::Costs.resolve(0)
    assert_match(/free trading/, SQA::Lab::Costs.warning(0.0))
    assert_nil SQA::Lab::Costs.warning(0.001)
  end

  def test_rejects_negative_or_non_numeric_fee
    assert_raises(SQA::Lab::Error) { SQA::Lab::Costs.resolve(-0.1) }
    assert_raises(SQA::Lab::Error) { SQA::Lab::Costs.resolve('free') }
  end
end

class LabStatsTest < Minitest::Test
  Stats = SQA::Lab::Stats

  def test_periods_per_year_follows_the_calendar
    assert_in_delta 252, Stats.periods_per_year(LabFixtures.weekdays(1600)), 10
  end

  def test_equity_and_max_drawdown
    curve = Stats.equity([0.10, -0.50, 0.20])

    assert_in_delta 0.66, curve.last
    assert_in_delta(-0.5, Stats.max_drawdown(curve))
    assert_in_delta 0.0, Stats.max_drawdown([1.0, 1.1, 1.2])
  end

  def test_sharpe_uses_sample_standard_deviation
    returns = [0.01, 0.03]

    assert_in_delta 0.02 / Math.sqrt(0.0002) * Math.sqrt(252), Stats.sharpe(returns, 252)
    assert_in_delta 0.0, Stats.sharpe([0.01, 0.01], 252)
  end

  def test_sortino_uses_shortfall_over_all_bars
    returns = [0.02, -0.02, 0.0, 0.0]

    assert_in_delta 0.0, Stats.sortino(returns, 252)
    assert_in_delta 0.01 / Math.sqrt(0.0001 / 2) * Math.sqrt(252), Stats.sortino([0.03, -0.01], 252)
  end

  def test_omega_and_summary
    assert_in_delta 3.0, Stats.omega([0.03, -0.01])
    assert_equal Float::INFINITY, Stats.omega([0.01])

    summary = Stats.summarize([0.0, 0.1, nil, Float::NAN], LabFixtures.weekdays(4))

    assert_in_delta 0.1, summary.total_return
    assert_equal 4, summary.bars
  end
end

class LabPnlTest < Minitest::Test
  Pnl = SQA::Lab::Pnl

  def setup
    # open, close
    @bars = LabFixtures.simple_bars([[100, 100], [100, 110], [121, 121], [121, 110], [110, 110]])
  end

  def test_fill_forward_and_lag
    assert_equal [0.0, 1.0, 1.0, 0.0], Pnl.fill_forward([nil, 1, nil, 0])
    assert_equal [0.0, 0.0, 1.0], Pnl.lag([1.0, 2.0, 3.0], 2)
    assert_equal [0.0, 0.0], Pnl.lag([1.0, 2.0], 5)
  end

  def test_signal_at_close_fills_at_the_next_open
    # Decide long on bar 0's close: filled at bar 1's open (100).
    pnl = Pnl.price(@bars, [1, nil, 0, nil, nil], fee: 0.0)

    assert_equal [0.0, 1.0, 1.0, 0.0, 0.0], pnl.held
    assert_in_delta 0.0, pnl.returns[0]
    assert_in_delta 0.10, pnl.returns[1]          # 100 -> 110 intraday
    assert_in_delta 0.10, pnl.returns[2]          # gap 110 -> 121 overnight, flat intraday
    assert_in_delta 0.0, pnl.returns[3]           # exit decided on bar 2, sold at bar 3's open (121)
    assert_in_delta 1.21, SQA::Lab::Stats.equity(pnl.returns).last
  end

  def test_fee_is_charged_on_every_change_in_weight
    pnl = Pnl.price(@bars, [1, nil, 0, nil, nil], fee: 0.01)

    assert_in_delta 0.02, pnl.costs.sum
    assert_in_delta 0.09, pnl.returns[1]
    assert_equal 2, Pnl.count_trades(pnl.delta_w)
  end

  def test_length_mismatch_raises
    assert_raises(SQA::Lab::Error) { Pnl.price(@bars, [1, 0], fee: 0.0) }
  end
end

class LabTradesTest < Minitest::Test
  def test_round_trip_pnl_matches_the_equity_curve
    bars = LabFixtures.simple_bars([[100, 100], [100, 110], [121, 121], [121, 110], [110, 110]])
    result = SQA::Lab::Backtest.run(bars, [1, nil, 0, nil, nil], fee: 0.01)
    trade = result.trades.first

    assert_equal 1, result.trades.size
    assert_equal :long, trade.side
    assert_equal bars.dates[1], trade.entry_date
    assert_equal bars.dates[3], trade.exit_date
    refute trade.open
    assert_in_delta result.equity.last - 1.0, trade.pnl
    assert_equal 1, result.trade_stats.wins
    assert_in_delta 0.4, result.trade_stats.exposure
    assert_equal Float::INFINITY, result.trade_stats.profit_factor
  end

  def test_flip_closes_one_trade_and_opens_another
    bars = LabFixtures.simple_bars([[100, 100], [100, 105], [105, 100], [100, 95], [95, 95]])
    result = SQA::Lab::Backtest.run(bars, [1, -1, nil, nil, nil], fee: 0.0)

    assert_equal %i[long short], result.trades.map(&:side)
    assert result.trades.last.open
    assert_in_delta 0.05, result.trades.first.pnl
    assert_in_delta 0.10, result.trades.last.pnl # short from 105: +4.76%, then +5%
  end

  def test_backtest_warnings
    bars = LabFixtures.simple_bars([[100, 100], [100, 105], [105, 100]])

    assert_match(/never traded/, SQA::Lab::Backtest.run(bars, [0, 0, 0]).warnings.join)
    notes = SQA::Lab::Backtest.run(bars, [2, nil, nil], fee: 0).warnings.join

    assert_match(/free trading/, notes)
    assert_match(/leverage/, notes)
  end

  def test_warmup_is_excluded_from_the_result
    bars = LabFixtures.simple_bars([[100, 100], [100, 105], [105, 100], [100, 95]])

    assert_equal 2, SQA::Lab::Backtest.run(bars, [1, 1, 1, 1], warmup: 2).bars.size
  end
end
