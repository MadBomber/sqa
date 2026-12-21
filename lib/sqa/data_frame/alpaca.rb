# lib/sqa/data_frame/alpaca.rb
# frozen_string_literal: true

#
# Alpaca Markets price-history adapter (Market Data API v2, daily bars), and
# SQA::Stock's default price source.
#
# Alpaca's free Basic plan serves full-market (SIP) history back to 2016 as
# long as a request ends at least 15 minutes in the past, so daily bars up to
# the last close are free. One request can name many symbols, which makes
# .recent_many the cheap way to update a whole store: a few requests instead
# of one per ticker. Credentials come from APCA_API_KEY_ID and
# APCA_API_SECRET_KEY (see SQA.alpaca_key_id / SQA.alpaca_secret_key), the
# names Alpaca's own SDKs read.
#
# Bars are requested split-adjusted but not dividend-adjusted
# (adjustment=split), and :adj_close_price is a copy of :close_price, as
# with the FMP and Stooq adapters.
#
# Alpaca writes class-share tickers with a dot (BRK.B) where the store uses
# a dash (BRK-B); requests and answers are translated both ways.
#
require 'faraday'
require 'json'

class SQA::DataFrame
  class Alpaca
    extend DailyPriceSource

    CONNECTION = Faraday.new(url: 'https://data.alpaca.markets')

    # Alpaca bar fields, renamed to the canonical columns.
    HEADER_MAPPING = %w[t o h l c].zip(YahooFinance::HEADERS.first(5)).to_h
                                  .merge("v" => YahooFinance::HEADERS[6]).freeze

    TRANSFORMERS = YahooFinance::TRANSFORMERS

    # Calendar days of history a compact (full: false) fetch requests.
    COMPACT_DAYS = 200

    # Alpaca's daily history starts here; a full fetch asks from this date.
    EARLIEST = Date.new(2016, 1, 1)

    # Query params every bars request carries: daily bars, split-adjusted
    # only, full-market (SIP) feed, Alpaca's maximum page size.
    BASE_PARAMS = { 'timeframe' => '1Day', 'adjustment' => 'split', 'feed' => 'sip', 'limit' => 10_000 }.freeze

    # Symbols named in one request, keeping the URL a sane length.
    BATCH_SIZE = 100

    # Seconds a request's end is held back: without a paid plan, SIP data
    # from the last 15 minutes is refused.
    RECENT_DATA_DELAY = 16 * 60

    ################################################################

    # .recent(ticker, full:, from_date:) comes from DailyPriceSource; it calls
    # .fetch_dataframe below.

    # Daily bars for many tickers in as few requests as possible.
    #
    # @param tickers [Array<String>] store tickers (BRK-B style)
    # @param window [Hash] full: / from_date: (see FetchWindow)
    # @return [Hash{String => SQA::DataFrame}] each ticker that had bars,
    #   keyed as given, sorted ascending, trimmed like .recent
    def self.recent_many(tickers, **window)
      fetch_window = FetchWindow.new(**window)
      start_date   = fetch_window.start_date(COMPACT_DAYS)

      tickers.each_slice(BATCH_SIZE).map { frames_for(it, start_date, fetch_window) }.reduce({}, :merge)
    end

    # @param batch [Array<String>] at most BATCH_SIZE tickers
    # @param start_date [Date, nil]
    # @param fetch_window [FetchWindow]
    # @return [Hash{String => SQA::DataFrame}] each ticker that had bars
    def self.frames_for(batch, start_date, fetch_window)
      bars_by_ticker(batch, start_date).transform_values { DailyPriceSource.finish(frame(it), fetch_window) }
    end
    private_class_method :frames_for

    # @param ticker [String]
    # @param start_date [Date, nil] earliest date wanted; nil for all history
    # @return [SQA::DataFrame]
    # @raise [ApiError] when Alpaca has no bars for the ticker
    def self.fetch_dataframe(ticker, start_date: nil)
      bars = bars_by_ticker([ticker], start_date)[ticker]
      ApiError.raise("Alpaca returned no rows for #{ticker}") if bars.nil? || bars.empty?

      frame(bars)
    end
    private_class_method :fetch_dataframe

    # Every bar for the tickers, following next_page_token to the end.
    #
    # @param tickers [Array<String>] at most BATCH_SIZE
    # @param start_date [Date, nil]
    # @return [Hash{String => Array<Hash>}] raw bars keyed by store ticker
    def self.bars_by_ticker(tickers, start_date)
      names = tickers.to_h { [api_symbol(it), it] }
      bars  = Hash.new { |hash, ticker| hash[ticker] = [] }
      each_page(names.keys, [start_date, EARLIEST].compact.max) { collect(bars, it, names) }
      bars
    end
    private_class_method :bars_by_ticker

    # Yields each page of bars for the symbols, following next_page_token.
    #
    # @param symbols [Array<String>] Alpaca symbols
    # @param start_date [Date]
    # @yieldparam page [Hash] a parsed response
    # @return [void]
    def self.each_page(symbols, start_date)
      token = nil
      loop do
        page = get_bars(request_params(symbols, start_date, token))
        yield page
        token = page['next_page_token'] or break
      end
    end
    private_class_method :each_page

    # Adds one page's bars to +bars+, keyed by store ticker.
    #
    # @param bars [Hash{String => Array<Hash>}]
    # @param page [Hash] a parsed response
    # @param names [Hash{String => String}] Alpaca symbol => store ticker
    # @return [void]
    def self.collect(bars, page, names)
      page['bars']&.each { |symbol, rows| bars[names.fetch(symbol) { symbol }].concat(rows) }
    end
    private_class_method :collect

    # @param bars [Array<Hash>] Alpaca bars ({"t" => "2024-01-03T05:00:00Z", "o" => ...})
    # @return [SQA::DataFrame] one row per bar, dated by the bar's day
    def self.frame(bars)
      rows = bars.map { |bar| bar.slice('o', 'h', 'l', 'c', 'v').merge('t' => bar['t'].to_s[0, 10]) }
      SQA::DataFrame.new(rows, transformers: TRANSFORMERS, mapping: HEADER_MAPPING)
    end
    private_class_method :frame

    # @param ticker [String] store ticker
    # @return [String] Alpaca's spelling: upper case, class shares with a dot
    def self.api_symbol(ticker) = ticker.to_s.upcase.tr('-', '.')

    # @param symbols [Array<String>] Alpaca symbols
    # @param start_date [Date]
    # @param token [String, nil] next_page_token from the previous page
    # @param now [Time]
    # @return [Hash] query params for /v2/stocks/bars
    def self.request_params(symbols, start_date, token, now: Time.now)
      BASE_PARAMS.merge('symbols' => symbols.join(','), 'start' => start_date.strftime('%Y-%m-%d'),
                        'end' => (now.utc - RECENT_DATA_DELAY).iso8601, 'page_token' => token).compact
    end

    # @return [Hash{String => String}] Alpaca's authentication headers
    # @raise [SQA::ConfigurationError] when either credential is unset
    def self.auth_headers
      { 'APCA-API-KEY-ID' => SQA.alpaca_key_id, 'APCA-API-SECRET-KEY' => SQA.alpaca_secret_key }
    end
    private_class_method :auth_headers

    # @param params [Hash]
    # @return [Hash] the parsed page
    # @raise [RateLimitError] on HTTP 429
    # @raise [ApiError] on any other non-200 answer
    def self.get_bars(params)
      response = CONNECTION.get('/v2/stocks/bars', params, auth_headers)
      check_status!(response)
      JSON.parse(response.body)
    end
    private_class_method :get_bars

    # @param response [#status, #body]
    # @raise [RateLimitError] on 429
    # @raise [ApiError] unless the status is 200
    def self.check_status!(response)
      status = response.status
      return if status == 200

      RateLimitError.raise('Alpaca HTTP 429 Too Many Requests') if status == 429
      ApiError.raise("Alpaca HTTP #{status}: #{error_message(response.body)}")
    end
    private_class_method :check_status!

    # @param body [String]
    # @return [String] Alpaca's {"message": ...}, or the start of the body
    def self.error_message(body)
      text   = body.to_s
      parsed = parse_json(text)
      (parsed.is_a?(Hash) && parsed['message']) || text[0, 120]
    end
    private_class_method :error_message

    # @param text [String]
    # @return [Object, nil] parsed JSON, or nil when it isn't JSON
    def self.parse_json(text)
      JSON.parse(text)
    rescue JSON::ParserError
      nil
    end
    private_class_method :parse_json
  end
end
