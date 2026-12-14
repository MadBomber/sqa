# lib/sqa/data_frame/alpha_vantage.rb
# frozen_string_literal: true

#
# Using the Alpha Vantage JSON interface
#

class SQA::DataFrame
  class AlphaVantage
    CONNECTION  = Faraday.new(url: 'https://www.alphavantage.co')
    HEADERS     = YahooFinance::HEADERS

    # The Alpha Vantage CSV format uses these exact column names:
    # timestamp, open, high, low, close, volume
    # We remap them to match Yahoo Finance column names for consistency
    HEADER_MAPPING = {
      "timestamp" => HEADERS[0],  # :timestamp (already matches, but explicit)
      "open"      => HEADERS[1],  # :open_price
      "high"      => HEADERS[2],  # :high_price
      "low"       => HEADERS[3],  # :low_price
      "close"     => HEADERS[4],  # :close_price (AND :adj_close_price - AV doesn't split these)
      "volume"    => HEADERS[6]   # :volume
    }.freeze

    # Transformers applied AFTER column renaming
    # Alpha Vantage CSV doesn't have adjusted_close, so we only transform what exists
    TRANSFORMERS  = YahooFinance::TRANSFORMERS

    # Free keys allow one request per second; the compact retry after a
    # refused full request waits this long so it isn't refused for bursting.
    RETRY_PAUSE = 1.2 # seconds

    ################################################################

    # Get recent data from Alpha Vantage API
    #
    # ticker String the security to retrieve
    # window Hash   full: (full history rather than compact, the last 100
    #               days) / from_date: (fetch data after this date, for
    #               incremental updates); see FetchWindow
    #
    # Returns: SQA::DataFrame sorted in ASCENDING order (oldest to newest)
    # Note: Alpha Vantage returns data newest-first, but we sort ascending for TA-Lib compatibility.
    # Alpha Vantage doesn't split close/adjusted_close, so adj_close_price is a copy of close_price.
    def self.recent(ticker, **window)
      fetch_window = FetchWindow.new(**window)
      DailyPriceSource.finish(fetch_with_fallback(ticker, fetch_window), fetch_window)
    end

    # Fetches the window's outputsize, falling back to compact when a
    # free-tier key is refused outputsize=full.
    #
    # @param ticker [String]
    # @param window [FetchWindow]
    # @return [SQA::DataFrame]
    def self.fetch_with_fallback(ticker, window)
      full = window.full
      fetch_dataframe(ticker, outputsize: full ? 'full' : 'compact')
    rescue ApiError => e
      raise unless full && premium_outputsize_error?(e.message)

      fetch_compact_after_refusal(ticker)
    end
    private_class_method :fetch_with_fallback

    # Free-tier keys can't use outputsize=full anymore (Alpha Vantage made it
    # a premium-only feature). Fall back to compact (~100 trading days)
    # rather than failing outright, pausing first so the retry isn't refused
    # for bursting.
    def self.fetch_compact_after_refusal(ticker)
      if $VERBOSE
        warn "Note: outputsize=full requires a premium Alpha Vantage plan; " \
             "using compact (~100 trading days) for #{ticker} instead."
      end
      sleep(RETRY_PAUSE)
      fetch_dataframe(ticker, outputsize: 'compact')
    end
    private_class_method :fetch_compact_after_refusal

    # Fetches one page of daily price CSV from Alpha Vantage and wraps it as
    # an SQA::DataFrame. Raises ApiError if Alpha Vantage responds with a
    # JSON error body instead of CSV (rate limit, bad symbol, premium-only
    # feature, etc.).
    def self.fetch_dataframe(ticker, outputsize:)
      body = fetch_csv(ticker, outputsize)
      check_json_error!(body)

      df = SQA::DataFrame::Table.read_csv(
        StringIO.new(body),
        types: { "open" => Float, "high" => Float, "low" => Float, "close" => Float, "volume" => Integer }
      )

      # Wrap in SQA::DataFrame with proper transformers
      # Note: mapping is applied first (renames columns), then transformers
      SQA::DataFrame.new(df, transformers: TRANSFORMERS, mapping: HEADER_MAPPING)
    end
    private_class_method :fetch_dataframe

    # @param ticker [String]
    # @param outputsize [String] 'full' or 'compact'
    # @return [String] the response body
    # @raise [RuntimeError] unless Alpha Vantage answered 200
    def self.fetch_csv(ticker, outputsize)
      response = CONNECTION.get(
        '/query',
        'function'   => 'TIME_SERIES_DAILY',
        'symbol'     => ticker.upcase,
        'apikey'     => SQA.av.key,
        'datatype'   => 'csv',
        'outputsize' => outputsize
      ).to_hash

      status = response[:status]
      raise "Bad Response: #{status}" unless status == 200

      response[:body]
    end
    private_class_method :fetch_csv

    # Alpha Vantage reports rate limits / bad symbols as a JSON body even
    # when datatype=csv was requested. Detect that before handing it to
    # the CSV parser, which would otherwise misparse it as garbage data
    # and fail later with a confusing missing-column error.
    #
    # @param body [String]
    # @raise [ApiError] when body is a JSON error document
    def self.check_json_error!(body)
      return unless body.lstrip.start_with?('{')

      parsed = JSON.parse(body)
      ApiError.raise(parsed['Information'] || parsed['Note'] || body)
    end
    private_class_method :check_json_error!

    # True if the Alpha Vantage error message is specifically about
    # outputsize=full requiring a premium plan (as opposed to a rate limit,
    # invalid symbol, or other error we shouldn't silently swallow).
    def self.premium_outputsize_error?(message)
      message.include?('outputsize=full') && message.include?('premium')
    end
    private_class_method :premium_outputsize_error?
  end
end
