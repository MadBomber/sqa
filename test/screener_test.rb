# test/screener_test.rb
# frozen_string_literal: true

require_relative 'test_helper'

class ScreenerTest < Minitest::Test
  DAYS = 60

  def setup
    @dir   = Dir.mktmpdir('sqa-screener')
    @store = SQA::Store::Market.new(File.join(@dir, 'sqa.db'))
    seed('up')    { |day| 100.0 + day }
    seed('down')  { |day| 200.0 - day }
    seed('flat')  { |day| 50.0 + (((day + 1) % 2) * 0.5) }
    seed('stale', days: DAYS - 1) { |day| 10.0 + day }
  end

  def teardown
    @store.close
    FileUtils.remove_entry(@dir)
  end

  def seed(ticker, days: DAYS)
    rows = (0...days).map do |day|
      close = yield(day)
      { 'timestamp' => (Date.new(2024, 1, 1) + day).iso8601, 'open_price' => close - 0.5, 'high_price' => close + 1.0,
        'low_price' => close - 1.0, 'close_price' => close, 'adj_close_price' => close, 'volume' => 1_000 + day }
    end
    @store.save_stock(ticker:, source: :test)
    @store.save_prices(ticker, rows)
  end

  def screen(where = nil, **) = SQA::Screener.run(where, store: @store, **)

  def tickers(rows) = rows.map { it['ticker'] }

  def closes(ticker) = @store.prices(ticker).map { it['close_price'] }

  ##################################
  ## Screener

  def test_condition_selects_tickers
    assert_equal %w[up], tickers(screen('close > sma_20'))
  end

  def test_rows_carry_ticker_timestamp_close_and_used_columns
    row = screen('rsi_14 > 50', tickers: ['up']).first

    assert_equal %w[ticker timestamp close rsi_14], row.keys
    assert_equal '2024-02-29', row['timestamp']
    assert_in_delta 159.0, row['close']
  end

  def test_order_and_limit
    rows = screen(order: 'roc_5 DESC', limit: 2)

    assert_equal %w[up flat], tickers(rows)
    assert_includes rows.first.keys, 'roc_5'
  end

  def test_columns_adds_shown_columns
    row = screen(columns: 'sma_5, macd_hist')

    assert_equal %w[ticker timestamp close sma_5 macd_hist], row.first.keys
  end

  def test_sql_functions_are_not_columns
    rows = screen("abs(close - sma_10) > 1 AND ticker LIKE 'd%'")

    assert_equal %w[down], tickers(rows)
    refute_includes rows.first.keys, 'abs'
  end

  def test_prev_compares_bars
    assert_equal %w[up], tickers(screen('close > close_prev AND close_prev > close_prev2'))
  end

  def test_stale_tickers_are_skipped_by_default
    refute_includes tickers(screen), 'stale'
    assert_includes tickers(screen(stale: :keep)), 'stale'
  end

  def test_tickers_limits_the_universe
    assert_equal %w[down], tickers(screen(tickers: ['DOWN']))
  end

  def test_as_of_screens_an_earlier_day
    row = screen(tickers: ['up'], as_of: '2024-01-31').first

    assert_equal '2024-01-31', row['timestamp']
    assert_in_delta 130.0, row['close']
  end

  def test_too_few_bars_gives_null
    row = screen(tickers: ['up'], bars: 10, columns: 'sma_20').first

    assert_nil row['sma_20']
  end

  def test_rejected_sql_raises_argument_error
    error = assert_raises(ArgumentError) { screen('close >') }

    assert_match(/SQLite rejected/, error.message)
  end

  def test_unknown_column_raises
    assert_raises(ArgumentError) { screen('nonsense_14 > 3') }
  end

  def test_bad_column_name_raises
    assert_raises(ArgumentError) { screen(columns: ['rsi-14']) }
  end

  def test_bad_universe_options_raise
    assert_raises(ArgumentError) { screen(stale: :maybe) }
    assert_raises(ArgumentError) { screen(bars: 0) }
  end

  def test_sql_shows_the_select
    screener = SQA::Screener.new('rsi_14 < 30', order: 'rsi_14', limit: 5, store: @store)

    assert_equal 'SELECT * FROM screen WHERE (rsi_14 < 30) ORDER BY rsi_14 LIMIT 5', screener.sql
  end

  ##################################
  ## Column values match TA-Lib's

  def value(name, ticker = 'up') = SQA::Screener::Column.parse(name).value(SQA::Screener::Bars.new(@store.prices(ticker)))

  def test_indicator_value_is_ta_libs_latest
    assert_in_delta SQAI.sma(closes('flat'), period: 5).last, value('sma_5', 'flat')
  end

  def test_options_reach_ta_lib
    refute_in_delta value('sma'), value('sma_5')
    refute_in_delta value('bbands_upper', 'flat'), value('bbands_20_3_upper', 'flat')
  end

  def test_output_selector_picks_that_output
    macd = SQAI.macd(closes('flat'))

    assert_in_delta macd[2].last, value('macd_hist', 'flat')
    assert_in_delta macd[1].last, value('macd_macd_signal', 'flat')
  end

  def test_prev_reads_an_earlier_bar
    sma = SQAI.sma(closes('flat'), period: 5)

    assert_in_delta sma[-2], value('sma_5_prev', 'flat')
    assert_in_delta sma[-4], value('sma_5_prev3', 'flat')
  end

  def test_series_suffix_reads_that_price
    assert_in_delta 1057.0, value('sma_5_volume')
  end

  def test_ohlc_indicator_runs
    assert_in_delta 2.0, value('atr_14'), 0.01
  end

  ##################################
  ## Column names

  def column(name) = SQA::Screener::Column.parse(name)

  def test_price_column
    parsed = column('adj_close_prev2')

    assert_nil parsed.call
    assert_equal 'adj_close', parsed.series
    assert_equal 2, parsed.offset
  end

  def test_longest_function_name_wins
    assert_equal 'PLUS_DI', column('plus_di_14').call.info.name
  end

  def test_options_take_ta_lib_types
    assert_equal({ acceleration: 0.02, maximum: 0.2 }, column('sar_0p02_0p2').call.options)
    assert_equal({ time_period: 20, nb_dev_up: 2.5 }, column('bbands_20_2p5').call.options)
  end

  def test_output_aliases
    assert_equal 0, column('bbands_upper').output
    assert_equal 2, column('bbands_lower_band').output
    assert_equal 1, column('stoch_slow_d').output
  end

  def test_bad_names_raise
    assert_raises(ArgumentError) { column('macd_bogus') }
    assert_raises(ArgumentError) { column('sma_1_2_3') }
    assert_raises(ArgumentError) { column('sma_2p5') }
    assert_raises(ArgumentError) { column('atr_14_volume') }
    assert_raises(ArgumentError) { column('beta_5') }
  end

  ##################################
  ## Expression

  def test_expression_names
    names = SQA::Screener::Expression.names("max(close, open) > MAX_252 AND ticker NOT IN ('rsi_14') OR x IS NULL")

    assert_equal %w[close open max_252 ticker x], names
    assert_equal %w[roc_1], SQA::Screener::Expression.names('roc_1 DESC NULLS LAST')
  end

  def test_expression_names_of_nil
    assert_empty SQA::Screener::Expression.names(nil)
  end
end
