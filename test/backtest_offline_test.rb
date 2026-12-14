# frozen_string_literal: true

require_relative 'test_helper'

# SQA::Backtest on a deterministic fake stock -- no network. The expected
# numbers were captured from the implementation before its Reek refactor.
class BacktestOfflineTest < Minitest::Test
  Frame = Struct.new(:data) do
    def [](column) = data[column]
  end
  FakeStock = Struct.new(:df, :ticker)

  def setup
    count  = 120
    dates  = weekdays(count, Date.new(2018, 1, 2)).map(&:to_s)
    prices = Array.new(count) { |i| 100 + (10 * Math.sin(i / 7.0)) + (i * 0.1) }
    @dates = dates
    @stock = FakeStock.new(Frame.new({ 'timestamp' => dates, 'adj_close_price' => prices }), 'abc')
  end

  def weekdays(count, day)
    list = []
    while list.size < count
      list << day unless day.saturday? || day.sunday?
      day += 1
    end
    list
  end

  SIGNALS = { 0 => :sell }.freeze

  # Buy on even-sized histories, sell on odd multiples of five, else hold.
  def strategy = ->(history) { history.size.even? ? :buy : SIGNALS.fetch(history.size % 5, :hold) }

  def test_all_cash_run_matches_the_pinned_results
    backtest = SQA::Backtest.new(stock: @stock, strategy: strategy)
    results  = backtest.run

    assert_equal 13, results.total_trades
    assert_equal 6, results.winning_trades
    assert_equal 7, results.losing_trades
    assert_in_delta 0.005150802729155839, results.total_return, 1e-12
    assert_in_delta 0.14755257660865936, results.sharpe_ratio, 1e-12
    assert_in_delta 0.144278481397725, results.max_drawdown, 1e-12
    assert_in_delta 1.0117967133570631, results.profit_factor, 1e-12
    assert_in_delta 10_051.508027291558, results.final_value, 1e-6
    assert_equal Date.new(2018, 1, 2), results.start_date
    assert_equal 120, backtest.equity_curve.size
  end

  def test_fractional_sizing_commission_and_date_window
    backtest = SQA::Backtest.new(stock: @stock, strategy: strategy, commission: 1.0, position_size: 0.5,
                                 start_date: @dates[10], end_date: @dates[100])
    results  = backtest.run

    assert_equal 10, results.total_trades
    assert_in_delta 0.03934578873507417, results.total_return, 1e-12
    assert_in_delta 1.2700489654324445, results.profit_factor, 1e-12
    assert_equal Date.parse(@dates[100]), results.end_date
    assert_equal 91, backtest.equity_curve.size
  end

  def test_a_strategy_without_a_known_interface_holds
    results = SQA::Backtest.new(stock: @stock, strategy: Object.new).run

    assert_equal 0, results.total_trades
    assert_in_delta 0.0, results.total_return
  end

  def test_metrics_are_plain_functions
    metrics = SQA::Backtest::Metrics

    assert_equal([0.1, -0.5], metrics.period_returns([10.0, 11.0, 5.5]).map { |r| r.round(10) })
    assert_in_delta 0.0, metrics.sharpe([0.0, 0.0])
    assert_equal Float::INFINITY, metrics.profit_factor(5.0, 0.0)
    assert_in_delta 0.0, metrics.average([])
  end

  def test_sizing_nets_out_the_commission
    sizing = SQA::Backtest::Parts::Sizing.new(commission: 1.0, position_size: 0.5)

    assert_equal 4, sizing.shares(100.0, 12.0)
    refute SQA::Backtest::Parts::Sizing.new(commission: 1.0, position_size: :all_cash).affordable?(10.0, 10.0)
  end
end
