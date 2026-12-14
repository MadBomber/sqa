# test/api/alpha_vantage_api_test.rb

require_relative '../test_helper'

class AlphaVantageAPITest < Minitest::Test
  Endpoint = AlphaVantageAPI::Endpoint

  def setup
    @stubs = Faraday::Adapter::Test::Stubs.new
    @api   = AlphaVantageAPI.new('KEY')
    @api.instance_variable_set(:@connection, Faraday.new(url: AlphaVantageAPI::BASE_URL) { it.adapter(:test, @stubs) })
  end

  def stub_query(&check)
    @stubs.get('/query') do |env|
      check&.call(env.params)
      [200, { 'Content-Type' => 'application/json' }, '{"ok": true}']
    end
  end

  # -- Endpoint ---------------------------------------------------------------

  def test_endpoint_defaults
    endpoint = Endpoint.new('DURABLES')
    assert_equal [], endpoint.required
    assert_equal({}, endpoint.optional)
  end

  def test_endpoint_arguments_merges_optional_defaults
    endpoint = Endpoint.new('SMA', %i[symbol], { datatype: 'json' })
    assert_equal({ datatype: 'json', symbol: 'IBM' }, endpoint.arguments(symbol: 'IBM'))
    assert_equal({ datatype: 'csv', symbol: 'IBM' }, endpoint.arguments(symbol: 'IBM', datatype: 'csv'))
  end

  def test_endpoint_arguments_rejects_missing_keywords
    endpoint = Endpoint.new('SMA', %i[symbol interval])
    error = assert_raises(ArgumentError) { endpoint.arguments({}) }
    assert_equal 'missing keywords: :symbol, :interval', error.message
    error = assert_raises(ArgumentError) { endpoint.arguments(symbol: 'IBM') }
    assert_equal 'missing keyword: :interval', error.message
  end

  def test_endpoint_arguments_rejects_unknown_keywords
    endpoint = Endpoint.new('SMA', %i[symbol])
    error = assert_raises(ArgumentError) { endpoint.arguments(symbol: 'IBM', bogus: 1) }
    assert_equal 'unknown keyword: :bogus', error.message
  end

  # -- generated endpoint methods ---------------------------------------------

  def test_every_endpoint_has_a_public_method
    AlphaVantageAPI::ENDPOINTS.each_key do |name|
      assert_respond_to @api, name
    end
  end

  def test_endpoint_method_sends_function_and_keywords
    sent = nil
    stub_query { sent = it }
    assert_equal({ 'ok' => true }, @api.sma(symbol: 'IBM', interval: 'daily', time_period: 10, series_type: 'close'))
    assert_equal({ 'apikey' => 'KEY', 'function' => 'SMA', 'symbol' => 'IBM', 'interval' => 'daily',
                   'time_period' => '10', 'series_type' => 'close', 'datatype' => 'json' }, sent)
  end

  def test_endpoint_method_omits_nil_optionals
    sent = nil
    stub_query { sent = it }
    @api.time_series_daily(symbol: 'IBM')
    assert_equal({ 'apikey' => 'KEY', 'function' => 'TIME_SERIES_DAILY', 'symbol' => 'IBM' }, sent)
  end

  def test_endpoint_method_requires_its_keywords
    assert_raises(ArgumentError) { @api.sma(symbol: 'IBM') }
    assert_raises(ArgumentError) { @api.durables(symbol: 'IBM') }
  end

  # -- query ------------------------------------------------------------------

  def test_query_passes_extra_keywords
    sent = nil
    stub_query { sent = it }
    @api.query(function: 'X', symbol: 'IBM', foo: 'bar', skipped: nil)
    assert_equal({ 'apikey' => 'KEY', 'function' => 'X', 'symbol' => 'IBM', 'foo' => 'bar' }, sent)
  end

  def test_query_returns_error_hash_on_faraday_error
    @stubs.get('/query') { raise Faraday::ConnectionFailed, 'down' }
    assert_equal({ error: 'Failed to retrieve data: down' }, @api.query(function: 'X'))
  end
end
