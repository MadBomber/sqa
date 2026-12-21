# frozen_string_literal: true

require_relative '../test_helper'

class DataFrameAlpacaTest < Minitest::Test
  Alpaca = SQA::DataFrame::Alpaca

  # The #status/#body a Faraday response gives SQA::DataFrame::Alpaca.
  FakeResponse = Struct.new(:status, :body)

  def bar(date, close)
    { 't' => "#{date}T05:00:00Z", 'o' => close - 1, 'h' => close + 1, 'l' => close - 2,
      'c' => close, 'v' => 1_000, 'n' => 10, 'vw' => close }
  end

  def page(bars, token = nil) = { 'bars' => bars, 'next_page_token' => token }.to_json

  # -- constants / interface ------------------------------------------------

  def test_connection_url
    assert_equal 'https://data.alpaca.markets', Alpaca::CONNECTION.url_prefix.to_s.chomp('/')
  end

  def test_is_a_selectable_stock_source
    assert_includes SQA::Stock::SOURCES, :alpaca
  end

  def test_api_symbol_uses_alpacas_spelling
    assert_equal 'AAPL', Alpaca.api_symbol('aapl')
    assert_equal 'BRK.B', Alpaca.api_symbol('brk-b')
  end

  def test_request_params_end_short_of_the_free_plans_recent_window
    now    = Time.utc(2026, 12, 19, 21, 0, 0)
    params = Alpaca.request_params(%w[AAPL MSFT], Date.new(2026, 12, 1), nil, now:)

    assert_equal 'AAPL,MSFT', params['symbols']
    assert_equal '1Day', params['timeframe']
    assert_equal 'split', params['adjustment']
    assert_equal 'sip', params['feed']
    assert_equal '2026-12-01', params['start']
    assert_equal '2026-12-19T20:44:00Z', params['end']
    refute params.key?('page_token')
  end

  def test_request_params_carry_the_page_token
    params = Alpaca.request_params(%w[AAPL], Alpaca::EARLIEST, 'abc')

    assert_equal '2016-01-01', params['start']
    assert_equal 'abc', params['page_token']
  end

  # -- recent (isolated via stubbed CONNECTION) -----------------------------

  def test_recent_parses_bars_into_canonical_columns
    df = with_pages(page('AAPL' => [bar('2024-01-03', 186.2), bar('2024-01-02', 185.5)])) { Alpaca.recent('aapl') }

    assert_equal 2, df.size
    %w[timestamp open_price high_price low_price close_price volume adj_close_price].each do |col|
      assert_includes df.columns, col
    end
    assert_equal %w[2024-01-02 2024-01-03], df.data['timestamp'].to_a
    assert_equal df.data['close_price'].to_a, df.data['adj_close_price'].to_a
  end

  def test_recent_from_date_excludes_the_boundary_day
    df = with_pages(page('AAPL' => [bar('2024-01-02', 185.5), bar('2024-01-03', 186.2)])) do
      Alpaca.recent('AAPL', from_date: Date.new(2024, 1, 2))
    end

    assert_equal ['2024-01-03'], df.data['timestamp'].to_a
  end

  def test_recent_follows_page_tokens
    pages = [page({ 'AAPL' => [bar('2024-01-02', 185.5)] }, 'next'), page('AAPL' => [bar('2024-01-03', 186.2)])]
    df    = with_pages(*pages) { Alpaca.recent('AAPL') }

    assert_equal %w[2024-01-02 2024-01-03], df.data['timestamp'].to_a
    assert_equal([nil, 'next'], @requests.map { it['page_token'] })
  end

  def test_recent_raises_when_there_are_no_bars
    error = assert_raises(ApiError) { with_pages(page({})) { Alpaca.recent('ZZZZ') } }
    assert_match(/no rows for ZZZZ/, error.message)
  end

  def test_recent_many_answers_every_ticker_from_one_request
    frames = with_pages(page('AAPL' => [bar('2024-01-03', 186.2)], 'BRK.B' => [bar('2024-01-03', 410.0)])) do
      Alpaca.recent_many(%w[aapl brk-b nope])
    end

    assert_equal %w[aapl brk-b], frames.keys.sort
    assert_equal [410.0], frames['brk-b'].data['close_price'].to_a
    assert_equal 1, @requests.size
    assert_equal 'AAPL,BRK.B,NOPE', @requests.first['symbols']
  end

  def test_rate_limit_raises_rate_limit_error
    assert_raises(RateLimitError) { with_pages(FakeResponse.new(429, '')) { Alpaca.recent('AAPL') } }
  end

  def test_other_errors_carry_alpacas_message
    response = FakeResponse.new(403, { 'message' => 'subscription does not permit querying recent SIP data' }.to_json)
    error    = assert_raises(ApiError) { with_pages(response) { Alpaca.recent('AAPL') } }

    assert_equal 'Alpaca HTTP 403: subscription does not permit querying recent SIP data', error.message
  end

  def test_missing_credentials_raise_configuration_error
    previous = SQA.instance_variable_get(:@alpaca_key_id)
    env      = ENV.delete('APCA_API_KEY_ID')
    SQA.instance_variable_set(:@alpaca_key_id, nil)

    assert_raises(SQA::ConfigurationError) { SQA.alpaca_key_id }
  ensure
    ENV['APCA_API_KEY_ID'] = env if env
    SQA.instance_variable_set(:@alpaca_key_id, previous)
  end

  # -- optional live integration -------------------------------------------

  def test_live_recent
    skip 'Requires Alpaca credentials and network access' unless ENV['RUN_INTEGRATION_TESTS']

    assert Alpaca.recent('AAPL').size.positive?
  end

  private

  # Answers each CONNECTION.get with the next of +answers+ (a JSON String
  # for a 200, or a FakeResponse), recording each request's params in
  # @requests and checking the credential headers were sent.
  def with_pages(*answers, &)
    @requests = []
    queue     = answers.map { it.is_a?(String) ? FakeResponse.new(200, it) : it }
    getter    = lambda do |_path, params, headers|
      assert_equal 'test-id', headers['APCA-API-KEY-ID']
      @requests << params
      queue.shift
    end
    with_credentials { Alpaca::CONNECTION.stub(:get, getter, &) }
  end

  def with_credentials
    saved = %i[@alpaca_key_id @alpaca_secret_key].to_h { [it, SQA.instance_variable_get(it)] }
    SQA.alpaca_key_id     = 'test-id'
    SQA.alpaca_secret_key = 'test-secret'
    yield
  ensure
    saved.each { |name, value| SQA.instance_variable_set(name, value) }
  end
end
