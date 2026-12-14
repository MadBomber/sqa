# test/stock_store_test.rb
# frozen_string_literal: true

require_relative 'test_helper'
require 'tmpdir'

# Exercises SQA::Stock against an injected market store, with no network at
# all. The pre-existing stock_test.rb skips most of its cases because they
# require live API calls; these do not.
class StockStoreTest < Minitest::Test
  # A price source that always fails, used to prove the error path wraps
  # cleanly without reaching for a network.
  class FailingSource
    TRANSFORMERS = {}.freeze

    def self.recent(*, **) = raise(ApiError, 'no network in tests')
  end

  # Stock's fallback source would otherwise be attempted after the primary
  # fails, so the fetch itself is stubbed rather than the source.
  class UnfetchableStock < SQA::Stock
    def fetch_fresh_dataframe = raise(ApiError, 'boom')
  end

  def setup
    @dir   = Dir.mktmpdir('sqa-stock-store')
    @store = SQA::Store::Market.new(File.join(@dir, 'sqa.db'))

    @original_data_dir    = SQA.config.data_dir
    @original_lazy_update = SQA.config.lazy_update

    SQA.config.data_dir    = @dir
    SQA.config.lazy_update = true # keeps should_update? from calling out

    # Creating a stock with no cached metadata triggers an optional overview
    # fetch. Stubbing the connection keeps these tests off the network (and off
    # the Alpha Vantage free tier's 25-requests-per-day budget).
    SQA::Stock.connection = Faraday.new do |builder|
      builder.adapter :test do |stub|
        stub.get(%r{/query}) { [200, {}, JSON.generate({ 'Symbol' => 'STUB', 'Name' => 'Stubbed Inc' })] }
      end
    end
  end

  def teardown
    SQA.config.data_dir    = @original_data_dir
    SQA.config.lazy_update = @original_lazy_update
    SQA::Stock.reset_connection!
    @store.close
    FileUtils.remove_entry(@dir)
  end

  # Every selectable source must satisfy what Stock#initialize resolves.
  def test_a_yahoo_finance_stock_loads_from_the_store
    seed_prices
    stock = SQA::Stock.new(ticker: 'aapl', source: :yahoo_finance, store: @store)

    assert_equal SQA::DataFrame::YahooFinance, stock.klass
    assert_equal SQA::DataFrame::YahooFinance::TRANSFORMERS, stock.transformers
    assert_equal 3, stock.df.size
  end

  # A new ticker whose requested source fails but whose fallback succeeds is
  # recorded under the fallback, so later updates ask the source that works.
  def test_a_fallback_fetch_records_the_fallback_as_the_source
    rows = [{ 'timestamp' => '2024-01-02', 'open_price' => 1.0, 'high_price' => 2.0, 'low_price' => 0.5,
              'close_price' => 1.5, 'adj_close_price' => 1.5, 'volume' => 10 }]
    failing = ->(*, **) { raise ApiError, 'FMP HTTP 402: not on your plan' }

    SQA::DataFrame::Fmp.stub(:recent, failing) do
      SQA::DataFrame::YahooFinance.stub(:recent, SQA::DataFrame.from_aofh(rows)) do
        stock = capture_io { @stock = SQA::Stock.new(ticker: 'hl', source: :fmp, store: @store) } && @stock

        assert_equal SQA::DataFrame::YahooFinance, stock.klass
        assert_equal 'yahoo_finance', @store.stock('hl')['source']
        assert_equal 1, @store.price_count('hl')
      end
    end
  end

  BAR = { 'timestamp' => '2024-01-02', 'open_price' => 1.0, 'high_price' => 2.0, 'low_price' => 0.5,
          'close_price' => 1.5, 'adj_close_price' => 1.5, 'volume' => 10 }.freeze

  def failing_source(message) = ->(*, **) { raise ApiError, message }

  # Runs the block with each adapter's .recent replaced: a DataFrame to
  # succeed, or an error message to fail.
  def with_sources(fmp:, yahoo:, alpha:, &)
    pick = ->(outcome) { outcome.is_a?(String) ? failing_source(outcome) : outcome }
    SQA::DataFrame::Fmp.stub(:recent, pick.call(fmp)) do
      SQA::DataFrame::YahooFinance.stub(:recent, pick.call(yahoo)) do
        SQA::DataFrame::AlphaVantage.stub(:recent, pick.call(alpha)) { capture_io(&) }
      end
    end
  end

  def test_alpha_vantage_is_the_last_fallback
    bars = SQA::DataFrame.from_aofh([BAR])
    with_sources(fmp: 'FMP HTTP 402', yahoo: 'Too Many Requests', alpha: bars) do
      @stock = SQA::Stock.new(ticker: 'paas', source: :fmp, store: @store)
    end

    assert_equal SQA::DataFrame::AlphaVantage, @stock.klass
    assert_equal 'alpha_vantage', @store.stock('paas')['source']
  end

  def test_when_every_source_fails_no_stock_record_is_left_behind
    error = assert_raises(SQA::DataFetchError) do
      with_sources(fmp: 'FMP HTTP 402', yahoo: 'Too Many Requests', alpha: 'premium endpoint') do
        SQA::Stock.new(ticker: 'paas', source: :fmp, store: @store)
      end
    end

    assert_match(/fmp: FMP HTTP 402; yahoo_finance: Too Many Requests; alpha_vantage: premium endpoint/, error.message)
    refute @store.stock?('paas')
  end

  def test_a_record_without_prices_does_not_pin_its_source
    @store.save_stock(ticker: 'paas', source: :yahoo_finance)
    bars = SQA::DataFrame.from_aofh([BAR])
    with_sources(fmp: bars, yahoo: 'Too Many Requests', alpha: 'unused') do
      @stock = SQA::Stock.new(ticker: 'paas', source: :fmp, store: @store)
    end

    assert_equal 'fmp', @store.stock('paas')['source']
    assert_equal 1, @store.price_count('paas')
  end

  def seed_prices(ticker = 'aapl', count: 3)
    @store.save_stock(ticker:, source: :fmp, name: 'Apple Inc', exchange: 'NASDAQ')
    rows = (1..count).map do |day|
      {
        'timestamp'       => format('2024-01-%02d', day),
        'open_price'      => 100.0 + day,
        'high_price'      => 101.0 + day,
        'low_price'       => 99.0 + day,
        'close_price'     => 100.5 + day,
        'adj_close_price' => 100.5 + day,
        'volume'          => 1_000 * day
      }
    end
    @store.save_prices(ticker, rows)
  end

  def write_legacy_csv(ticker, header: 'timestamp,open_price,high_price,low_price,close_price,volume,adj_close_price')
    File.write(File.join(@dir, "#{ticker}.csv"), <<~CSV)
      #{header}
      2024-01-01,100.0,101.0,99.0,100.5,1000,100.5
      2024-01-02,100.5,102.0,100.0,101.5,2000,101.5
    CSV
  end

  def stock(ticker = 'aapl', **) = SQA::Stock.new(ticker:, store: @store, **)

  #############################################
  ## Loading from the store

  def test_loads_prices_from_the_store_without_network
    seed_prices

    subject = stock

    assert_equal 3, subject.df.size
    assert_equal %w[2024-01-01 2024-01-02 2024-01-03], subject.df['timestamp'].to_a
  end

  def test_prices_arrive_oldest_first_for_talib
    seed_prices

    prices = stock.df['adj_close_price'].to_a

    assert_equal prices.sort, prices, 'TA-Lib requires ascending chronological order'
    assert_in_delta 101.5, prices.first
  end

  def test_loads_metadata_from_the_store
    seed_prices

    subject = stock

    assert_equal 'aapl',      subject.ticker
    assert_equal 'Apple Inc', subject.name
    assert_equal 'NASDAQ',    subject.exchange
    assert_equal :fmp,        subject.source
  end

  def test_dataframe_carries_the_expected_columns
    seed_prices

    assert_equal %w[timestamp open_price high_price low_price close_price adj_close_price volume].sort,
                 stock.df.columns.sort
  end

  def test_cached_predicate_requires_both_metadata_and_prices
    @store.save_stock(ticker: 'bare', source: :fmp)

    seed_prices
    assert stock('aapl').cached?

    refute SQA::Stock.allocate.tap { |s|
      s.instance_variable_set(:@store, @store)
      s.instance_variable_set(:@ticker, 'bare')
    }.cached?,
           'metadata without prices is not a usable cache'
  end

  #############################################
  ## Persisting metadata

  def test_save_data_writes_through_to_the_store
    seed_prices
    subject = stock
    subject.data.overview = { 'sector' => 'Technology' }
    subject.save_data

    assert_equal 'Technology', @store.stock('aapl')['overview']['sector']
  end

  def test_save_data_round_trips_through_a_new_instance
    seed_prices
    subject = stock
    subject.indicators = { 'rsi' => 14 }
    subject.save_data

    assert_equal({ 'rsi' => 14 }, stock.indicators)
  end

  #############################################
  ## Legacy CSV adoption

  def test_adopts_a_legacy_csv_instead_of_fetching
    write_legacy_csv('aapl')

    subject = stock

    assert_equal 2, subject.df.size
    assert_equal 2, @store.price_count('aapl'), 'the adopted rows must land in the store'
  end

  def test_adoption_leaves_the_legacy_file_untouched
    write_legacy_csv('aapl')
    before = File.read(File.join(@dir, 'aapl.csv'))

    stock

    assert_equal before, File.read(File.join(@dir, 'aapl.csv')), 'adoption reads, it does not consume'
  end

  def test_adoption_normalizes_pre_migration_column_names
    write_legacy_csv('old', header: 'date,open,high,low,close,volume')

    subject = stock('old')

    assert_includes subject.df.columns, 'open_price'
    assert_includes subject.df.columns, 'adj_close_price'
    refute_includes subject.df.columns, 'open'
    assert_in_delta 100.5, subject.df['adj_close_price'].to_a.first, 0.001,
                    'adj_close_price should fall back to close for pre-migration files'
  end

  def test_store_wins_over_a_legacy_csv
    seed_prices
    write_legacy_csv('aapl')

    assert_equal 3, stock.df.size, 'the store is authoritative once populated'
  end

  def test_adoption_happens_only_once
    write_legacy_csv('aapl')
    stock
    stock

    assert_equal 2, @store.price_count('aapl'), 'a second load must not duplicate adopted rows'
  end

  def test_builds_a_stock_for_every_price_source
    seed_prices

    %i[alpha_vantage fmp stooq yahoo_finance].each do |source|
      s = stock(source:)

      assert_equal SQA::DataFrame::YahooFinance::TRANSFORMERS, s.transformers, source.to_s
    end
  end

  #############################################
  ## Failure

  def test_unfetchable_ticker_raises_a_helpful_error
    error = assert_raises(SQA::DataFetchError) do
      UnfetchableStock.new(ticker: 'nope', store: @store)
    end

    assert_match(/Unable to fetch data for nope/, error.message)
    assert_match(/SQA::Store::Importer/, error.message, 'the error should name the recovery path')
  end

  def test_failing_source_class_is_resolvable
    # Guards the constantize path Stock uses to turn :failing_source into a class
    assert_equal FailingSource, "#{self.class}::FailingSource".constantize
  end
end
