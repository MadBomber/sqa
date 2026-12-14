# frozen_string_literal: true

require_relative 'test_helper'
require 'tmpdir'

# When SQA::Stock asks a price source for new bars: only when a newer
# completed session can exist, and not again within price_recheck_minutes.
# Uses Yahoo Finance as the source (it needs no API key) with its .recent
# stubbed, so nothing reaches the network.
class StockRefreshTest < Minitest::Test
  # Saturday 2024-01-06, 1 pm New York: the last completed session is Friday 2024-01-05.
  SATURDAY = Time.utc(2024, 1, 6, 18)

  def setup
    @dir   = Dir.mktmpdir('sqa-stock-refresh')
    @store = SQA::Store::Market.new(File.join(@dir, 'sqa.db'))
    @saved = { lazy_update: SQA.config.lazy_update, price_recheck_minutes: SQA.config.price_recheck_minutes }
    SQA.config.lazy_update           = false
    SQA.config.price_recheck_minutes = 30
    @calls = 0
  end

  def teardown
    @saved.each { |key, value| SQA.config.public_send(:"#{key}=", value) }
    @store.close
    FileUtils.remove_entry(@dir)
  end

  def seed(last_day)
    @store.save_stock(ticker: 'ibm', source: :yahoo_finance, name: 'IBM')
    rows = (1..last_day).map do |day|
      { 'timestamp' => format('2024-01-%02d', day), 'open_price' => 1.0, 'high_price' => 2.0, 'low_price' => 0.5,
        'close_price' => 1.5, 'adj_close_price' => 1.5, 'volume' => 10 }
    end
    @store.save_prices('ibm', rows)
  end

  # Builds the stock with Yahoo's .recent answering `answer` (or raising it).
  def load_stock(answer = SQA::DataFrame.from_aofh([]))
    recent = lambda do |*, **|
      @calls += 1
      answer.is_a?(Exception) ? raise(answer) : answer
    end
    SQA::DataFrame::YahooFinance.stub(:recent, recent) do
      capture_io { @stock = SQA::Stock.new(ticker: 'ibm', source: :yahoo_finance, store: @store) }
    end
    @stock
  end

  # A stock built without any fetch, for asking should_update? at chosen times.
  def quiet_stock
    SQA.config.lazy_update = true
    stock = SQA::Stock.new(ticker: 'ibm', source: :yahoo_finance, store: @store)
    SQA.config.lazy_update = false
    stock
  end

  def test_no_fetch_when_the_last_completed_session_is_stored
    seed(5)

    refute quiet_stock.should_update?(SATURDAY)
  end

  def test_fetch_when_a_newer_session_can_exist
    seed(4)

    assert quiet_stock.should_update?(SATURDAY)
  end

  def test_no_refetch_within_the_recheck_interval
    seed(4)
    @store.record_price_check('ibm', at: SATURDAY - (10 * 60))

    refute quiet_stock.should_update?(SATURDAY)
  end

  def test_refetch_after_the_recheck_interval
    seed(4)
    @store.record_price_check('ibm', at: SATURDAY - (40 * 60))

    assert quiet_stock.should_update?(SATURDAY)
  end

  def test_zero_minutes_disables_the_recheck_interval
    seed(4)
    @store.record_price_check('ibm', at: SATURDAY - 60)
    SQA.config.price_recheck_minutes = 0

    assert quiet_stock.should_update?(SATURDAY)
  end

  def test_an_answer_is_recorded_and_stops_the_next_ask
    seed(4) # 2024 data: always stale today

    load_stock
    load_stock

    assert_equal 1, @calls, 'the second stock relies on the first one\'s check'
    refute_nil @store.price_checked_at('ibm')
  end

  def test_a_failed_fetch_is_not_recorded
    seed(4)

    load_stock(RateLimitError.new('Yahoo Finance HTTP 429'))

    assert_equal 1, @calls
    assert_nil @store.price_checked_at('ibm')
    assert_equal 4, @stock.df.size, 'the stored bars are still used'
  end

  def test_new_bars_are_stored
    seed(4)
    bar = { 'timestamp' => '2024-01-05', 'open_price' => 1.0, 'high_price' => 2.0, 'low_price' => 0.5,
            'close_price' => 1.7, 'adj_close_price' => 1.7, 'volume' => 10 }

    assert_equal 5, load_stock(SQA::DataFrame.from_aofh([bar])).df.size
  end
end
