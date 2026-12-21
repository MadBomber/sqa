# test/correlation_test.rb
# frozen_string_literal: true

require_relative 'test_helper'

class CorrelationTest < Minitest::Test
  DAYS = 40

  # Daily closes that wiggle: up on even days, down on odd days.
  WIGGLE = ->(day) { 100.0 + (day.even? ? 1.0 : -1.0) + (day * 0.1) }

  def setup
    @dir   = Dir.mktmpdir('sqa-correlation')
    @store = SQA::Store::Market.new(File.join(@dir, 'sqa.db'))
    seed('base', &WIGGLE)
    seed('twin') { |day| 2 * WIGGLE.call(day) }                       # same moves, twice the price
    seed('mirror') { |day| 300.0 - WIGGLE.call(day) }                 # the opposite moves
    seed('short', first: DAYS - 10, &WIGGLE)                           # too little history to compare
  end

  def teardown
    @store.close
    FileUtils.remove_entry(@dir)
  end

  def seed(ticker, first: 0)
    rows = (first...DAYS).map do |day|
      close = yield(day)
      { 'timestamp' => (Date.new(2024, 1, 1) + day).iso8601, 'open_price' => close, 'high_price' => close,
        'low_price' => close, 'close_price' => close, 'adj_close_price' => close, 'volume' => 1_000 }
    end
    @store.save_stock(ticker:, source: :test)
    @store.save_prices(ticker, rows)
  end

  def test_returns_are_keyed_by_the_later_date
    rows = [{ 'timestamp' => '2024-01-01', 'close_price' => 100.0 },
            { 'timestamp' => '2024-01-02', 'close_price' => 110.0 },
            { 'timestamp' => '2024-01-03', 'close_price' => 99.0 }]

    returns = SQA::Correlation.returns(rows)

    assert_equal %w[2024-01-02 2024-01-03], returns.keys
    assert_in_delta 0.10, returns['2024-01-02']
    assert_in_delta(-0.10, returns['2024-01-03'])
  end

  def test_a_zero_close_gives_no_return
    rows = [{ 'timestamp' => '2024-01-01', 'close_price' => 0 }, { 'timestamp' => '2024-01-02', 'close_price' => 5 }]

    assert_empty SQA::Correlation.returns(rows)
  end

  def test_aligned_keeps_only_shared_dates_in_order
    first  = { 'b' => 2.0, 'a' => 1.0, 'c' => 3.0 }
    second = { 'c' => 30.0, 'a' => 10.0 }

    assert_equal [[1.0, 3.0], [10.0, 30.0]], SQA::Correlation.aligned(first, second)
  end

  def test_pearson
    assert_in_delta 1.0, SQA::Correlation.pearson([1, 2, 3], [2, 4, 6])
    assert_in_delta(-1.0, SQA::Correlation.pearson([1, 2, 3], [3, 2, 1]))
    assert_nil SQA::Correlation.pearson([1, 1, 1], [1, 2, 3])
    assert_nil SQA::Correlation.pearson([1], [1])
    assert_nil SQA::Correlation.pearson([1, 2], [1, 2, 3])
  end

  def test_min_days
    assert_equal 96, SQA::Correlation.min_days(120)
    assert_equal 2, SQA::Correlation.min_days(1)
  end

  def test_between_two_tickers_that_move_alike
    pair = SQA::Correlation.between('base', 'TWIN', market: @store, days: 30)

    assert_equal 'twin', pair.ticker
    assert_equal 30, pair.days
    assert_in_delta 1.0, pair.correlation, 0.01
  end

  def test_between_tickers_that_share_too_few_days
    pair = SQA::Correlation.between('base', 'short', market: @store, days: 30)

    assert_nil pair.correlation
    assert_equal 9, pair.days
  end

  def test_against_lists_the_least_correlated_first_and_leaves_out_itself_and_the_short
    pairs = SQA::Correlation.against('BASE', market: @store, days: 30)

    assert_equal %w[mirror twin], pairs.map(&:ticker)
    assert_operator pairs.first.correlation, :<, -0.9
  end

  def test_against_named_tickers_only
    assert_equal %w[twin], SQA::Correlation.against('base', market: @store, tickers: %w[TWIN], days: 30).map(&:ticker)
  end
end
