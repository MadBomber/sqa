# frozen_string_literal: true

require_relative '../test_helper'

class AlphaVantageTest < Minitest::Test
  AV_CSV = <<~CSV
    timestamp,open,high,low,close,volume
    2024-01-03,185.5,187.0,185.0,186.2,48000000
    2024-01-02,185.0,186.0,184.0,185.5,50000000
  CSV

  def test_connection_constant_exists
    refute_nil SQA::DataFrame::AlphaVantage::CONNECTION
    assert_kind_of Faraday::Connection, SQA::DataFrame::AlphaVantage::CONNECTION
  end

  def test_headers_constant_exists
    refute_nil SQA::DataFrame::AlphaVantage::HEADERS
    assert_kind_of Array, SQA::DataFrame::AlphaVantage::HEADERS
  end

  def test_header_mapping_constant_exists
    refute_nil SQA::DataFrame::AlphaVantage::HEADER_MAPPING
    assert_kind_of Hash, SQA::DataFrame::AlphaVantage::HEADER_MAPPING
  end

  def test_transformers_constant_exists
    refute_nil SQA::DataFrame::AlphaVantage::TRANSFORMERS
    assert_kind_of Hash, SQA::DataFrame::AlphaVantage::TRANSFORMERS
  end

  def test_header_mapping_has_required_keys
    mapping = SQA::DataFrame::AlphaVantage::HEADER_MAPPING

    assert mapping.key?("timestamp")
    assert mapping.key?("open")
    assert mapping.key?("high")
    assert mapping.key?("low")
    assert mapping.key?("close")
    # NOTE: Alpha Vantage CSV doesn't provide adjusted_close separately
    # (close IS the adjusted close in their API)
    assert mapping.key?("volume")
  end

  def test_transformers_are_procs
    SQA::DataFrame::AlphaVantage::TRANSFORMERS.each_value do |transformer|
      assert_kind_of Proc, transformer
    end
  end

  def test_responds_to_recent
    assert_respond_to SQA::DataFrame::AlphaVantage, :recent
  end

  def test_recent_requires_ticker
    skip "Requires API key and network access" unless ENV['RUN_INTEGRATION_TESTS']

    assert_raises ArgumentError do
      SQA::DataFrame::AlphaVantage.recent
    end
  end

  def test_recent_returns_dataframe_with_valid_ticker
    skip "Requires API key and network access" unless ENV['RUN_INTEGRATION_TESTS']

    df = SQA::DataFrame::AlphaVantage.recent('AAPL')

    refute_nil df
    assert_kind_of SQA::DataFrame, df
    assert df.height.positive?
  end

  def test_recent_with_full_option
    skip "Requires API key and network access" unless ENV['RUN_INTEGRATION_TESTS']

    df = SQA::DataFrame::AlphaVantage.recent('AAPL', full: true)

    refute_nil df
    # Full dataset should have more rows than compact
    assert df.height > 100
  end

  def test_recent_with_from_date_option
    skip "Requires API key and network access" unless ENV['RUN_INTEGRATION_TESTS']

    from_date = Date.today - 30
    df = SQA::DataFrame::AlphaVantage.recent('AAPL', from_date: from_date)

    refute_nil df
  end

  def test_recent_handles_invalid_ticker
    skip "Requires API key and network access" unless ENV['RUN_INTEGRATION_TESTS']

    assert_raises RuntimeError do
      SQA::DataFrame::AlphaVantage.recent('INVALID_TICKER_9999')
    end
  end

  def test_recent_encodes_symbol_as_a_single_param
    params = with_recorded_request { SQA::DataFrame::AlphaVantage.recent('brk&b#x') }

    assert_equal(
      { 'function' => 'TIME_SERIES_DAILY', 'symbol' => 'BRK&B#X', 'apikey' => 'test-key',
        'datatype' => 'csv', 'outputsize' => 'compact' },
      params
    )
  end

  def test_recent_full_requests_full_outputsize
    params = with_recorded_request { SQA::DataFrame::AlphaVantage.recent('aapl', full: true) }

    assert_equal 'full', params['outputsize']
  end

  def test_a_refused_full_request_waits_before_the_compact_retry
    calls  = []
    pauses = []
    fetch  = lambda do |_ticker, outputsize:|
      calls << outputsize
      raise ApiError, 'The outputsize=full parameter value is a premium feature' if outputsize == 'full'

      SQA::DataFrame.from_aofh([{ 'timestamp' => '2024-01-02', 'close_price' => 1.0 }])
    end

    klass = SQA::DataFrame::AlphaVantage
    klass.stub(:fetch_dataframe, fetch) do
      klass.stub(:sleep, ->(seconds) { pauses << seconds }) { klass.recent('PAAS', full: true) }
    end

    assert_equal %w[full compact], calls
    assert_equal [klass::RETRY_PAUSE], pauses
  end

  def test_connection_url
    connection = SQA::DataFrame::AlphaVantage::CONNECTION
    assert_equal 'https://www.alphavantage.co', connection.url_prefix.to_s.chomp('/')
  end

  private

  # Runs the block against a recording connection; returns the params the
  # first request sent.
  def with_recorded_request(&)
    conn, sent = TestHTTP.recording_connection('https://www.alphavantage.co', AV_CSV)
    SQA.stub(:av_api_key, 'test-key') do
      SQA::DataFrame::AlphaVantage::CONNECTION.stub(:get, ->(*args) { conn.get(*args) }, &)
    end
    sent.first
  end
end
