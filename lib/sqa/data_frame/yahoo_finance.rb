# lib/sqa/data_frame/yahoo_finance.rb
# frozen_string_literal: true

#
# Yahoo Finance unofficial "chart" JSON API adapter.
#
# Yahoo dropped the server-rendered history table this adapter used to
# scrape years ago (financial.yahoo.com is now a JS-rendered SPA), so that
# approach no longer works at all. This rewrite instead calls the same
# undocumented query2.finance.yahoo.com JSON endpoints that Yahoo's own
# website uses, proven out in examples/09_dividend_quality_screener.rb.
#
# No API key and no official daily quota, which makes this a good fallback
# for SQA::Stock when the default Alpaca source and the FMP fallback
# (lib/sqa/data_frame/alpaca.rb, fmp.rb) fail or run out of quota. The tradeoff: it's an
# unauthenticated scrape of Yahoo's internal API, so it can break if Yahoo
# changes their site, and Yahoo does its own IP-based rate limiting on the
# crumb endpoint (429 "Too Many Requests") if hit too often from one
# network. Set YF_COOKIE / YF_CRUMB (from a real browser session, via
# DevTools -> Network tab on finance.yahoo.com) to bypass the handshake if
# that happens.
#
# Uses curl for the cookie/crumb handshake -- curl's native cookie jar
# handles redirects/SameSite reliably in a way plain Faraday/Net::HTTP does
# not.
#
require 'faraday'
require 'json'
require 'tempfile'
require 'shellwords'

class SQA::DataFrame
  class YahooFinance
    # Request headers that pass for a browser; the curl handshake sends the
    # same User-Agent.
    BASE_HEADERS = {
      'User-Agent' => 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) ' \
                      'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
      'Accept' => 'application/json, text/plain, */*',
      'Accept-Language' => 'en-US,en;q=0.9',
      'Referer' => 'https://finance.yahoo.com',
      'Origin' => 'https://finance.yahoo.com'
    }.freeze
    COOKIE_TTL = 1_800 # 30 minutes

    # Seconds to stop calling Yahoo after it answers 429 Too Many Requests.
    # Retrying sooner, handshake included, only extends Yahoo's block.
    RATE_LIMIT_COOLDOWN = 900 # 15 minutes

    CONNECTION = Faraday.new(url: 'https://query2.finance.yahoo.com')
    HEADERS    = [
      :timestamp,       # 0
      :open_price,      # 1
      :high_price,      # 2
      :low_price,       # 3
      :close_price,     # 4
      :adj_close_price, # 5
      :volume          # 6
    ].freeze

    # Column transformers applied AFTER renaming. Shared by every daily price
    # adapter (and SQA::Stock); adj_close_price is omitted because not every
    # source provides one.
    TRANSFORMERS = {
      HEADERS[1] => ->(v) { v.to_f.round(3) },  # :open_price
      HEADERS[2] => ->(v) { v.to_f.round(3) },  # :high_price
      HEADERS[3] => ->(v) { v.to_f.round(3) },  # :low_price
      HEADERS[4] => ->(v) { v.to_f.round(3) },  # :close_price
      HEADERS[6] => lambda(&:to_i)              # :volume
    }.freeze

    # Calendar days requested for a "compact" (full: false) fetch when no
    # from_date is given. Matches Fmp and Stooq's COMPACT_DAYS.
    COMPACT_DAYS = 200

    # period1 used for a full-history fetch. Yahoo clamps this to the symbol's
    # actual listing date, so it just means "everything you have".
    EARLIEST_DATE = Date.new(1970, 1, 1)

    class << self
      attr_accessor :cookie, :crumb, :auth_at

      # @return [Time, nil] when the current rate-limit cool-down ends
      attr_accessor :rate_limited_until

      # Starts a cool-down: every request fails at once until it ends.
      #
      # @param now [Time]
      # @return [Time] when the cool-down ends
      def rate_limited!(now = Time.now)
        self.rate_limited_until = now + RATE_LIMIT_COOLDOWN
      end

      # @param now [Time]
      # @return [Boolean] true while a cool-down is running
      def cooling_down?(now = Time.now)
        until_time = rate_limited_until
        !until_time.nil? && now < until_time
      end

      # @param now [Time]
      # @return [void]
      # @raise [RateLimitError] while a cool-down is running
      def check_rate_limit!(now = Time.now)
        return unless cooling_down?(now)

        RateLimitError.raise("Yahoo Finance rate limit: not calling Yahoo again until #{rate_limited_until.strftime('%H:%M')}")
      end
    end

    ################################################################

    # Get recent daily data from Yahoo Finance.
    #
    # ticker    String  the security to retrieve (e.g. "AAPL")
    # window    Hash    full: (full available history rather than the last
    #                   COMPACT_DAYS) / from_date: (fetch data strictly AFTER
    #                   this date, for incremental updates; overrides the
    #                   compact window); see FetchWindow
    #
    # Returns: SQA::DataFrame sorted ASCENDING (oldest to newest) for TA-Lib.
    def self.recent(ticker, **window)
      fetch_window = FetchWindow.new(**window)
      period1 = fetch_window.start_date(COMPACT_DAYS) || EARLIEST_DATE
      rows    = rows_from_chart(chart(ticker, period1:, period2: Date.today + 1))

      ensure_daily!(ticker, rows)

      sqa_df = SQA::DataFrame.new(rows)
      sqa_df.data = fetch_window.trim(sqa_df.data).sort("timestamp", descending: false)
      sqa_df
    end

    # Fetch the chart JSON for `ticker` over an explicit period1/period2 window
    # (Dates, converted to Unix seconds).
    #
    # Yahoo's `range` parameter is deliberately not supported. Asking for
    # `range=max&interval=1d` makes Yahoo silently downsample -- it answers
    # with weekly or quarterly bars while still reporting a 1d interval, and
    # those land in a daily series looking entirely legitimate. An explicit
    # window returns true daily data, so the option that invites the mistake
    # is simply not offered.
    #
    # @return [Hash] the chart.result[0] payload
    def self.chart(ticker, period1:, period2:)
      params = {
        interval: '1d',
        period1:  period1.to_time.to_i,
        period2:  period2.to_time.to_i
      }

      body = get_json("/v8/finance/chart/#{ticker.upcase}", params)

      err = body.dig('chart', 'error')
      ApiError.raise(err['description']) if err

      result = body.dig('chart', 'result', 0)
      ApiError.raise("Yahoo Finance returned no chart data for #{ticker}") if result.nil?

      result
    end
    private_class_method :chart

    # Raises unless `rows` really are daily bars.
    #
    # Yahoo answers a 1d request with coarser data rather than an error when it
    # decides the window is too wide, so granularity has to be checked rather
    # than trusted -- weekly bars stored as daily would silently corrupt every
    # indicator computed from them. The median gap is used because a genuine
    # daily series still contains long holiday breaks.
    #
    # @param ticker [String]
    # @param rows [Array<Hash>] rows from {rows_from_chart}
    # @param max_gap [Integer] largest plausible median gap, in days, between
    #   consecutive daily bars: a three-day weekend plus stacked holidays
    # @return [void]
    # @raise [ApiError] if the series is coarser than daily
    def self.ensure_daily!(ticker, rows, max_gap: 5)
      return if rows.size < 3

      dates  = rows.map { |row| Date.parse(row['timestamp']) }.sort
      median = median_gap(dates)
      return if median <= max_gap

      ApiError.raise(
        "Yahoo Finance returned #{median}-day bars for #{ticker}, not daily " \
        "(#{rows.size} rows over #{dates.first}..#{dates.last})"
      )
    end

    # @param dates [Array<Date>] sorted, at least two
    # @return [Integer] the median gap, in days, between consecutive dates
    def self.median_gap(dates)
      gaps = dates.each_cons(2).map { |a, b| (b - a).to_i }.sort
      gaps[gaps.size / 2]
    end
    private_class_method :median_gap

    # Convert one chart() result into an array of row Hashes ready for
    # SQA::DataFrame.new, using SQA's canonical column names directly.
    def self.rows_from_chart(result)
      timestamps = Array(result['timestamp'])
      ApiError.raise("Yahoo Finance returned no rows") if timestamps.empty?

      timestamps.zip(*chart_series(result)).filter_map { |row| row_from_chart(row) }
    end

    # The parallel value arrays of a chart() result: open, high, low, close,
    # volume and adjclose (the close when Yahoo gives no adjclose).
    #
    # @param result [Hash] chart.result[0]
    # @return [Array<Array>]
    def self.chart_series(result)
      indicators = result['indicators'] || {}
      quote      = indicators.dig('quote', 0) || {}
      adjclose   = Array(indicators.dig('adjclose', 0, 'adjclose') || quote['close'])

      %w[open high low close volume].map { |k| Array(quote[k]) } << adjclose
    end
    private_class_method :chart_series
    # Deliberately public: Yahoo rate-limits the chart endpoint by network
    # path, so bin/sqa-yf-fetch fetches the same JSON from inside a real
    # browser and needs to convert it. Parsing lives here, in one place,
    # rather than being duplicated by that caller.

    # One row from the parallel arrays zipped in rows_from_chart:
    # [timestamp, open, high, low, close, volume, adjclose]. Returns nil for
    # a market-holiday / gap-padding row (no close price).
    def self.row_from_chart(row)
      ts, op, h, l, c, v, adj = row
      return nil if c.nil?

      values = [Time.at(ts).utc.strftime('%Y-%m-%d'), *[op, h, l].map { |price| price&.to_f }, c.to_f, (adj || c).to_f, v.to_i]
      HEADERS.map(&:to_s).zip(values).to_h
    end
    private_class_method :row_from_chart

    # Perform a GET against the chart API with the cookie/crumb Yahoo
    # requires, and parse the JSON body.
    def self.get_json(path, params)
      check_rate_limit!
      cookie, crumb = cookie_and_crumb
      query_params = params.transform_keys(&:to_s).merge('crumb' => crumb)
      headers = BASE_HEADERS.merge('Cookie' => cookie)

      response = CONNECTION.get(path, query_params, headers)
      check_status!(response)

      JSON.parse(response.body)
    end
    private_class_method :get_json

    # Raises unless the response is a 200; a 429 also starts a cool-down.
    #
    # @param response [#status, #body]
    # @return [void]
    # @raise [RateLimitError] on 429
    # @raise [ApiError] on any other non-200 status
    def self.check_status!(response)
      status = response.status
      return if status == 200

      if status == 429
        rate_limited!
        RateLimitError.raise('Yahoo Finance HTTP 429 Too Many Requests')
      end
      ApiError.raise("Yahoo Finance HTTP #{status}: #{response.body.to_s[0, 120]}")
    end
    private_class_method :check_status!

    # Raises unless the crumb endpoint answered with a crumb; "Too Many
    # Requests" also starts a cool-down.
    #
    # @param crumb [String]
    # @return [void]
    def self.check_crumb!(crumb)
      if crumb.include?('Too Many')
        rate_limited!
        RateLimitError.raise("Yahoo Finance crumb request: #{crumb}")
      end
      ApiError.raise("Failed to obtain Yahoo Finance crumb: #{crumb}") if crumb.empty? || crumb.length > 60
    end
    private_class_method :check_crumb!

    # Returns a cached [cookie, crumb] pair (or the YF_COOKIE/YF_CRUMB env
    # override), re-acquiring via #acquire_cookie_and_crumb once it's older
    # than COOKIE_TTL.
    def self.cookie_and_crumb
      env_pair = ENV.values_at('YF_COOKIE', 'YF_CRUMB')
      return env_pair if env_pair.all?

      refresh_auth! if auth_stale?
      [cookie, crumb]
    end
    private_class_method :cookie_and_crumb

    # @param now [Integer] Unix seconds
    # @return [Boolean] true when there is no cookie/crumb pair or it is older than COOKIE_TTL
    def self.auth_stale?(now = Time.now.to_i)
      stamp = auth_at
      stamp.nil? || now - stamp > COOKIE_TTL
    end
    private_class_method :auth_stale?

    # Acquires a fresh cookie/crumb pair and stamps it.
    def self.refresh_auth!
      self.cookie, self.crumb = acquire_cookie_and_crumb
      self.auth_at = Time.now.to_i
    end
    private_class_method :refresh_auth!

    def self.acquire_cookie_and_crumb
      cookie_path = Tempfile.create('sqa_yf_').tap(&:close).path
      crumb = fetch_crumb(cookie_path)
      check_crumb!(crumb)

      [cookie_header(cookie_path), crumb]
    ensure
      File.delete(cookie_path) if cookie_path && File.exist?(cookie_path)
    end
    private_class_method :acquire_cookie_and_crumb

    # Visits finance.yahoo.com to fill the cookie jar, then asks for a crumb.
    #
    # @param cookie_path [String] curl cookie-jar file
    # @return [String] the crumb endpoint's answer, stripped
    def self.fetch_crumb(cookie_path)
      jar    = cookie_path.shellescape
      agent  = "User-Agent: #{BASE_HEADERS['User-Agent']}".shellescape

      `curl -s -L -c #{jar} -H #{agent} -H "Accept: text/html" "https://finance.yahoo.com/" -o /dev/null 2>&1`

      `curl -s -b #{jar} -H #{agent} -H "Referer: https://finance.yahoo.com" \
        "https://query2.finance.yahoo.com/v1/test/getcrumb" 2>&1`.strip
    end
    private_class_method :fetch_crumb

    # @param cookie_path [String] curl (Netscape-format) cookie-jar file
    # @return [String] "name=value; ..." for the Cookie header
    # @raise [ApiError] when the jar holds no cookies
    def self.cookie_header(cookie_path)
      header = File.readlines(cookie_path).filter_map { |line| cookie_pair(line) }.join('; ')
      ApiError.raise('No cookies obtained from Yahoo Finance') if header.empty?

      header
    end
    private_class_method :cookie_header

    # @param line [String] one cookie-jar line
    # @return [String, nil] "name=value", or nil for a comment, blank or
    #   malformed line
    def self.cookie_pair(line)
      return if line.start_with?('#')

      parts = line.chomp.split("\t")
      "#{parts[5]}=#{parts[6]}" if parts.length >= 7
    end
    private_class_method :cookie_pair
  end
end
