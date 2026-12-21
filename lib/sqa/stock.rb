# lib/sqa/stock.rb

# Represents a stock with price history, metadata, and technical analysis capabilities.
# This is the primary domain object for interacting with stock data.
#
# @example Basic usage
#   stock = SQA::Stock.new(ticker: 'AAPL')
#   prices = stock.df["adj_close_price"].to_a
#   puts stock.to_s
#
# @example With different data source
#   stock = SQA::Stock.new(ticker: 'MSFT', source: :yahoo_finance)
#
class SQA::Stock
  extend Forwardable

  # Sources tried, in order, after the requested :source (:alpaca unless
  # .new is given another) when a fresh (uncached) fetch fails; the
  # requested source is never tried twice.
  # FMP (~250 requests/day, up to ~5 years of history, but its free plan
  # refuses many symbols) comes first. Yahoo Finance's unofficial API (no
  # key, no official quota, but liable to IP-based rate limiting) is next.
  # Alpha Vantage is last: its free tier is 25 requests/day and ~100 trading
  # days of history, which is still enough for most indicators when nothing
  # else answers.
  FALLBACK_SOURCES = %i[fmp yahoo_finance alpha_vantage].freeze

  # @deprecated Use FALLBACK_SOURCES; kept for code that reads the first fallback.
  FALLBACK_SOURCE = FALLBACK_SOURCES.first

  # Characters of each source's error kept in the all-sources-failed message.
  FAILURE_TEXT = 100

  # Alpha Vantage TOP_GAINERS_LOSERS lists converted by .top
  TOP_COLLECTIONS = %w[top_gainers top_losers most_actively_traded].freeze

  # Overview fields kept as Strings by #merge_overview; all others become Floats.
  OVERVIEW_STRING_FIELDS = %w[address asset_type cik country currency description dividend_date ex_dividend_date
                              exchange fiscal_year_end industry latest_quarter name sector symbol].freeze

  # Data sources accepted by .new, each naming an SQA::DataFrame adapter.
  SOURCES = %i[alpaca alpha_vantage fmp stooq yahoo_finance].freeze

  # Default Alpha Vantage API URL
  # @return [String] The base URL for Alpha Vantage API
  ALPHA_VANTAGE_URL = "https://www.alphavantage.co".freeze

  # @deprecated Use {.connection} method instead. Will be removed in v1.0.0
  # @return [Faraday::Connection] Legacy constant for backward compatibility
  CONNECTION = Faraday.new(url: ALPHA_VANTAGE_URL)

  # Pure conversions of API payloads and arguments used by SQA::Stock.
  module Conversions
    module_function

    # Normalizes a data source and rejects one with no SQA::DataFrame adapter.
    #
    # @param source [Symbol, String] The requested data source
    # @return [Symbol] The source as a Symbol
    # @raise [SQA::BadParameterError] If source is not one of SOURCES
    def source_symbol(source)
      symbol = source.to_s.to_sym
      return symbol if SOURCES.include?(symbol)

      raise SQA::BadParameterError,
            "Unknown source #{source.inspect}; expected one of: #{SOURCES.join(', ')}"
    end

    # Converts every entry of each TOP_COLLECTIONS list in +mash+ in place
    # (see .typed_top_entry).
    #
    # @param mash [Hashie::Mash] Parsed TOP_GAINERS_LOSERS response
    # @return [Hashie::Mash] The same mash
    def typed_top(mash)
      keys = mash.top_gainers.first.keys
      TOP_COLLECTIONS.flat_map { |collection| mash.public_send(collection) }
                     .each { |entry| typed_top_entry(entry, keys) }
      mash
    end

    # Converts one top-movers entry in place: 'ticker' stays a String,
    # 'volume' becomes an Integer and every other field a Float.
    #
    # @param entry [Hashie::Mash]
    # @param keys [Array<String>] Field names to convert
    # @return [Array<String>] keys
    def typed_top_entry(entry, keys)
      keys.each do |key|
        next if key == 'ticker'

        entry[key] = key == 'volume' ? entry[key].to_i : entry[key].to_f
      end
    end

    # Snake-cases the keys of an OVERVIEW response; OVERVIEW_STRING_FIELDS
    # keep their String values, every other value becomes a Float.
    #
    # @param raw [Hash]
    # @return [Hash]
    def normalize_overview(raw)
      raw.to_h do |key, value|
        field = key.underscore
        [field, OVERVIEW_STRING_FIELDS.include?(field) ? value : value.to_f]
      end
    end
  end

  # Class-level API: the shared Faraday connection, source validation and
  # the cached top movers. Extended into SQA::Stock.
  module ClassMethods
    # Returns the current Faraday connection for API requests.
    # Allows injection of custom connections for testing or different configurations.
    #
    # @return [Faraday::Connection] The current connection instance
    def connection
      @connection ||= default_connection
    end

    # Sets a custom Faraday connection.
    # Useful for testing with mocks/stubs or configuring different API endpoints.
    #
    # @param conn [Faraday::Connection] Custom Faraday connection to use
    # @return [Faraday::Connection] The connection that was set
    def connection=(conn)
      @connection = conn
    end

    # Creates the default Faraday connection to Alpha Vantage.
    #
    # @return [Faraday::Connection] A new connection to Alpha Vantage API
    def default_connection
      Faraday.new(url: ALPHA_VANTAGE_URL)
    end

    # Resets the connection to default.
    # Useful for testing cleanup to ensure fresh state between tests.
    #
    # @return [nil]
    def reset_connection!
      @connection = nil
    end

    # Normalizes a data source and rejects one with no SQA::DataFrame adapter.
    #
    # @param source [Symbol, String] The requested data source
    # @return [Symbol] The source as a Symbol
    # @raise [SQA::BadParameterError] If source is not one of SOURCES
    def validate_source!(source)
      Conversions.source_symbol(source)
    end

    # Fetches top gainers, losers, and most actively traded stocks from Alpha Vantage.
    # Results are cached after the first call.
    #
    # @return [Hashie::Mash] Object with top_gainers, top_losers, and most_actively_traded arrays
    #
    # @example
    #   top = SQA::Stock.top
    #   top.top_gainers.each { |stock| puts "#{stock.ticker}: +#{stock.change_percentage}%" }
    #   top.top_losers.first.ticker  # => "XYZ"
    #
    def top
      @top ||= Conversions.typed_top(Hashie::Mash.new(query_json('function' => 'TOP_GAINERS_LOSERS')))
    end

    # GETs Alpha Vantage's /query with +params+ plus the API key and parses
    # the JSON body.
    #
    # @param params [Hash{String => String}] Query parameters
    # @return [Hash]
    def query_json(params)
      JSON.parse(connection.get('/query', params.merge('apikey' => SQA.av.key)).to_hash[:body])
    end

    # Resets the cached top gainers/losers data.
    # Useful for testing or forcing a refresh.
    #
    # @return [nil]
    def reset_top!
      @top = nil
    end
  end

  # Decides whether new bars should be requested for this stock, and fetches
  # them. Needs @source, @klass, @df and @ticker plus #store and
  # #verbose_warn from the includer.
  module PriceRefresh
    # Fetches recent data from API and appends to existing DataFrame.
    # Only called if should_update? returns true.
    #
    # @return [void]
    def update_dataframe_with_recent_data
      refresh_prices if should_update?
    end

    # Asks the source for bars since the newest stored one and records the
    # price check. A failure is only warned about: the cached data stands.
    #
    # @return [void]
    def refresh_prices
      append_recent_prices
      # An answer, even an empty one, counts as a check; a failure does not.
      store.record_price_check(@ticker)
    rescue StandardError => e
      # Common causes: rate limits, network issues, API errors
      warn "Warning: Could not update #{@ticker} from API (#{e.class}: #{e.message}). Using cached data."
    end

    # Fetches bars since the newest stored one; when any come back, stores
    # them and reloads @df.
    #
    # @return [void]
    def append_recent_prices
      # Rows are ascending (oldest first, TA-Lib compatible), so .last is the most recent date
      recent = @klass.recent(@ticker, from_date: Date.parse(@df["timestamp"].to_a.last))
      return unless recent && recent.size.positive?

      # The (ticker, timestamp) primary key absorbs any overlap with what we
      # already hold, so no in-memory deduplication is needed first.
      store.save_prices(@ticker, recent.to_aofh)
      @df = SQA::DataFrame.from_aofh(store.prices(@ticker))
    end

    # Determines whether the DataFrame should be updated from the API.
    # Returns false if lazy_update is enabled, the source's API key is
    # missing, the store already holds the last completed session's bar, or
    # the source was asked about this ticker within `price_recheck_minutes`.
    #
    # @param now [Time] injectable for tests
    # @return [Boolean] true if update should proceed, false otherwise
    def should_update?(now = Time.now)
      return false if SQA.config.lazy_update
      return false if missing_api_key?

      !current?(now) && !checked_recently?(now)
    end

    # Whether the source needs a credential that is not configured. Yahoo
    # Finance needs none.
    #
    # @return [Boolean]
    def missing_api_key?
      credential_readers.each { |reader| SQA.public_send(reader) }
      false
    rescue SQA::ConfigurationError
      true
    end

    # The SQA readers of this stock's source's credentials; each raises
    # SQA::ConfigurationError when its environment variable is unset.
    #
    # @return [Array<Symbol>] empty for a source that needs none
    def credential_readers
      { alpaca:        %i[alpaca_key_id alpaca_secret_key],
        alpha_vantage: %i[av_api_key],
        fmp:           %i[fmp_api_key] }.fetch(@source, [])
    end

    # Whether the newest stored bar is the last completed trading session's
    # (or later), so no newer bar can exist yet.
    #
    # @param now [Time]
    # @return [Boolean]
    def current?(now = Time.now)
      return false unless @df && @df.size.positive?

      Date.parse(@df["timestamp"].to_a.last) >= SQA::MarketCalendar.last_completed_session(now)
    rescue ArgumentError => e
      verbose_warn "Warning: Could not parse last timestamp for #{@ticker} (#{e.message}). Will attempt update."
      false
    end

    # Whether this ticker's source was asked for new bars within
    # `price_recheck_minutes` (by this or another program sharing sqa.db).
    #
    # @param now [Time]
    # @return [Boolean]
    def checked_recently?(now = Time.now)
      minutes = SQA.config.price_recheck_minutes.to_i
      return false unless minutes.positive?

      checked = store.price_checked_at(@ticker)
      !checked.nil? && now - checked < minutes * 60
    end
  end

  extend ClassMethods
  include PriceRefresh

  # @!attribute [rw] data
  #   @return [SQA::DataFrame::Data] Stock metadata (ticker, name, exchange, etc.)
  # @!attribute [rw] df
  #   @return [SQA::DataFrame] Price and volume data as a DataFrame
  # @!attribute [rw] klass
  #   @return [Class] The data source class (e.g., SQA::DataFrame::AlphaVantage)
  # @!attribute [rw] transformers
  #   @return [Hash] Column transformers for data normalization
  # @!attribute [rw] strategy
  #   @return [SQA::Strategy, nil] Optional trading strategy attached to this stock
  attr_accessor :data, :df, :klass, :transformers, :strategy

  # Creates a new Stock instance and loads or fetches its data.
  #
  # @param ticker [String] The stock ticker symbol (e.g., 'AAPL', 'MSFT')
  # @param source [Symbol, String] The data source to use, one of SOURCES (:alpaca, the
  #   default: Alpaca's free Basic plan serves full-market daily bars back to
  #   2016, and without Alpaca keys a new ticker moves straight on to
  #   FALLBACK_SOURCES; :fmp, :yahoo_finance or :alpha_vantage; :stooq also exists but stooq.com now requires solving
  #   a JavaScript proof-of-work challenge, so it no longer works from a
  #   plain HTTP client)
  # @raise [SQA::BadParameterError] If source is not one of SOURCES
  # @raise [SQA::DataFetchError] If data cannot be fetched (from :source or
  #   any of FALLBACK_SOURCES) and no cached data exists
  #
  # @example
  #   stock = SQA::Stock.new(ticker: 'AAPL')
  #   stock = SQA::Stock.new(ticker: 'GOOG', source: :yahoo_finance)
  #
  # @param ticker [String] The stock ticker symbol
  # @param source [Symbol] The data source to use
  # @param store [SQA::Store::Market, nil] Persistence layer; defaults to the
  #   configured `sqa.db`. Injectable so a Stock can be tested against a
  #   throwaway database.
  def initialize(ticker:, source: :alpaca, store: nil)
    @ticker = ticker.downcase
    @source = self.class.validate_source!(source)
    @store  = store
    warn_unvalidated_ticker(ticker)

    @klass = source_class(@source)
    @transformers = @klass::TRANSFORMERS

    @data = load_or_create_data
    @df   = update_dataframe
  end

  # Warns that +ticker+ could not be validated -- only when nothing is cached
  # and the result would actually be reported. $VERBOSE is tested first
  # because SQA::Ticker.valid? can trigger a download of the ticker universe,
  # and there is no reason to pay for that to build a warning nobody will see.
  #
  # @param ticker [String]
  # @return [void]
  def warn_unvalidated_ticker(ticker)
    return unless $VERBOSE && !cached? && !SQA::Ticker.valid?(ticker)

    warn "Warning: Ticker #{ticker} could not be validated. Proceeding anyway."
  end

  # The market store backing this stock.
  #
  # @return [SQA::Store::Market]
  def store = @store ||= SQA::Store.market

  # Whether both metadata and prices are already held for this ticker.
  #
  # @return [Boolean]
  def cached? = store.stock?(@ticker) && store.price_count(@ticker).positive?

  # Loads existing metadata from the store, or creates a minimal structure and
  # attempts to fetch an overview from the API.
  #
  # @return [SQA::DataFrame::Data] The loaded or created metadata
  #
  # A stored record with no prices (left by a fetch that failed before
  # stocks rows were deferred until prices exist) is treated as new, so its
  # recorded source does not pin the ticker to a source that never worked.
  # The record is written by #persist_prices once prices are stored.
  def load_or_create_data
    record = store.stock(@ticker)

    if record && store.price_count(@ticker).positive?
      @data = SQA::DataFrame::Data.new(record)
    else
      create_data

      # Optional metadata: price data alone is enough, so a failure here is only warned about.
      update
    end

    @data
  end

  # Creates a new minimal data structure for the stock.
  #
  # @return [SQA::DataFrame::Data] The newly created data object
  def create_data
    @data = SQA::DataFrame::Data.new(ticker: @ticker, source: @source, indicators: {})
  end

  # Updates the stock's overview data from the API.
  # Silently handles errors since overview data is optional.
  #
  # @return [void]
  #
  # @example Update stock metadata from API
  #   stock = SQA::Stock.new(ticker: 'AAPL')
  #   stock.update  # Fetches latest company overview data
  #   stock.data.overview['market_capitalization']  # => 2500000000000
  #   stock.data.overview['pe_ratio']  # => 28.5
  #
  # @example Update is safe if API fails
  #   stock.update  # No error raised if API is unavailable
  #   # Warning logged but stock remains usable with cached data
  #
  def update
    merge_overview
  rescue StandardError => e
    # Log warning but don't fail - overview data is optional
    # Common causes: rate limits, network issues, API errors
    warn "Warning: Could not fetch overview data for #{@ticker} (#{e.class}: #{e.message}). Continuing without it."
  end

  # Enriches the stock's overview with company fundamentals from Financial
  # Modeling Prep (FMP): executives and dividend history that Alpha Vantage's
  # OVERVIEW doesn't provide, plus name / sector / industry / P/E / market cap.
  #
  # FMP values are merged into (and take precedence in) the existing overview
  # Hash, so this composes with whatever Alpha Vantage already populated.
  # Requires FMP_API_KEY in the environment.
  #
  # @param include_executives [Boolean] fetch the executives list (1 API call)
  # @param include_dividends [Boolean] fetch dividend history (1 API call)
  # @return [Hash] The merged overview
  #
  # @example
  #   stock = SQA::Stock.new(ticker: 'AAPL')
  #   stock.merge_fmp_overview
  #   stock.overview['ceo']          # => "Mr. Timothy D. Cook"
  #   stock.overview['sector']       # => "Technology"
  #   stock.overview['executives']   # => [{ "name" => ..., "title" => ... }, ...]
  #   stock.overview['dividends']    # => [{ "date" => ..., "dividend" => ... }, ...]
  #
  def merge_fmp_overview(include_executives: true, include_dividends: true)
    fmp = SQA::FMP.overview(@ticker,
                            include_executives: include_executives,
                            include_dividends:  include_dividends)
    @data.overview = (@data.overview || {}).merge(fmp)
  end

  # Persists the stock's metadata to the market store.
  #
  # @return [String] The ticker written
  def save_data
    store.save_stock(
      ticker:     @data.ticker || @ticker,
      source:     @data.source || @source,
      name:       @data.name,
      exchange:   @data.exchange,
      overview:   @data.overview   || {},
      indicators: @data.indicators || {}
    )
  end

  # @!method ticker
  #   @return [String] The stock's ticker symbol
  # @!method name
  #   @return [String, nil] The company name
  # @!method exchange
  #   @return [String, nil] The exchange where the stock trades
  # @!method source
  #   @return [Symbol] The data source (one of SOURCES)
  # @!method indicators
  #   @return [Hash] Cached indicator values
  # @!method indicators=(value)
  #   @param value [Hash] New indicator values
  # @!method overview
  #   @return [Hash, nil] Company overview data from API
  def_delegators :@data, :ticker, :name, :exchange, :source, :indicators, :indicators=, :overview

  # Updates the DataFrame with price data.
  # Loads from cache if available, otherwise fetches from API.
  # Applies migrations for old data formats and updates with recent data.
  #
  # @return [void]
  # @raise [SQA::DataFetchError] If data cannot be fetched and no cache exists
  # Loads price data into {#df} from the store, adopting a legacy CSV or
  # fetching from the API if the store holds nothing yet.
  #
  # The column-renaming and adj_close_price migrations that this method used to
  # perform on every load are gone: the `prices` table names its columns, so
  # there is no longer a format to sniff.
  #
  # @return [SQA::DataFrame] The loaded prices
  # @raise [SQA::DataFetchError] If data cannot be fetched and nothing is cached
  def update_dataframe
    rows = stored_or_legacy_rows
    return @df = fetch_and_store_prices if rows.empty?

    @df = SQA::DataFrame.from_aofh(rows)
    update_dataframe_with_recent_data
    @df
  end

  # Rows already in the store, falling back to a legacy CSV adoption.
  #
  # @return [Array<Hash>] Possibly empty
  def stored_or_legacy_rows
    rows = store.prices(@ticker)
    rows.empty? ? adopt_legacy_csv : rows
  end

  # Adopts a pre-SQLite `<ticker>.csv` from data_dir into the store.
  #
  # This is what makes upgrading free: the first run after the store landed
  # finds the old cache and imports it instead of re-fetching history the user
  # already had. The source file is read, never modified or removed.
  #
  # @return [Array<Hash>] The rows now held, or [] if there was no legacy file
  def adopt_legacy_csv
    legacy = SQA.data_dir + "#{@ticker}.csv"
    return [] unless legacy.exist?

    imported = SQA::Store::Importer.price_rows_from_csv(legacy)
    return [] if imported.empty?

    persist_prices(imported)
    verbose_warn "Adopted legacy #{legacy.basename} into the market store"

    store.prices(@ticker)
  end

  # Fetches full history and writes it to the store.
  #
  # @return [SQA::DataFrame]
  # @raise [SQA::DataFetchError]
  def fetch_and_store_prices
    df = fetch_fresh_dataframe
    persist_prices(df.to_aofh)
    df
  rescue StandardError => e
    raise SQA::DataFetchError.new(
      "Unable to fetch data for #{@ticker}. Please ensure an API key is set, or import an existing " \
      "cache with SQA::Store::Importer. Error: #{e.message}",
      original: e
    )
  end

  # Fetches the full price history from @klass (the requested :source),
  # then each of FALLBACK_SOURCES in turn, skipping the one already tried. One source's failure (rate limit, missing key, network)
  # doesn't necessarily mean the other's will too.
  #
  # @return [SQA::DataFrame]
  def fetch_fresh_dataframe
    failures = []
    fetch_sources.each do |source|
      df = fetch_from(source, failures)
      return df if df
    end
    raise ApiError, "every source failed -- #{failures.join('; ')}"
  end

  # Fetches full history from one source, adopting it when it isn't the
  # current one. On failure records "source: message" in `failures`.
  #
  # @return [SQA::DataFrame, nil] nil when the source failed
  def fetch_from(source, failures)
    df = source_class(source).recent(@ticker, full: true)
    adopt_source(source) unless source == @source
    df
  rescue StandardError => e
    failures << "#{source}: #{e.message[0, FAILURE_TEXT]}"
    warn "Warning: Could not fetch #{@ticker} from #{source} (#{e.class}: #{e.message})."
    nil
  end

  # @return [Array<Symbol>] the requested source, then each fallback not already tried
  def fetch_sources
    [@source, *FALLBACK_SOURCES].uniq
  end

  # @param source [Symbol]
  # @return [Class] the SQA::DataFrame adapter for `source`
  def source_class(source)
    "SQA::DataFrame::#{source.to_s.camelize}".constantize
  end

  # Makes `source` this stock's source of record -- in memory and in the
  # store -- after its history was fetched from there. Without this a ticker
  # whose first fetch fell back would be recorded under the source that
  # failed, and every later update would ask that source again and append
  # its price basis onto the fallback's.
  #
  # @param source [Symbol]
  # @return [Symbol]
  def adopt_source(source)
    @source       = source
    @klass        = source_class(source)
    @transformers = @klass::TRANSFORMERS
    @data.source  = source if @data
    source
  end

  # Writes rows for this ticker, creating the parent stocks row if the price
  # data arrived before any metadata did.
  #
  # @param rows [Array<Hash>]
  # @return [Integer] Rows written
  # Writes the stock's record (with the source its prices really came from)
  # the first time prices are stored, then the prices.
  def persist_prices(rows)
    if store.price_count(@ticker).zero?
      @data ? save_data : store.save_stock(ticker: @ticker, source: @source)
    end
    store.save_prices(@ticker, rows)
  end

  # @deprecated Use {#update_dataframe} instead. Will be removed in v1.0.0
  # @return [void]
  def update_the_dataframe
    verbose_warn "[SQA DEPRECATION] update_the_dataframe is deprecated; use update_dataframe instead"
    update_dataframe
  end

  # Emits a warning only when Ruby is running verbose ($VERBOSE / -w).
  #
  # @param message [String]
  # @return [void]
  def verbose_warn(message)
    warn message if $VERBOSE
  end

  # Returns a human-readable string representation of the stock.
  #
  # @return [String] Summary including ticker, data points count, and date range
  #
  # @example
  #   stock.to_s  # => "aapl with 252 data points from 2023-01-03 to 2023-12-29"
  def to_s
    "#{ticker} with #{@df.size} data points from #{@df["timestamp"].to_a.first} to #{@df["timestamp"].to_a.last}"
  end
  # NOTE: CSV data is stored in ascending chronological order (oldest to newest)
  # This ensures compatibility with TA-Lib indicators which expect arrays in this order
  alias inspect to_s

  # Fetches and merges company overview data from Alpha Vantage API.
  # Converts API response keys to snake_case and appropriate data types.
  #
  # @return [Hash] The merged overview data
  # @raise [ApiError] If the API returns an error response
  def merge_overview
    @data.overview = Conversions.normalize_overview(fetch_overview)
  end

  # The raw Alpha Vantage OVERVIEW response for this ticker.
  #
  # @return [Hash]
  # @raise [ApiError] If the API returns an "Information" (error) response
  def fetch_overview
    raw = self.class.query_json('function' => 'OVERVIEW', 'symbol' => ticker.upcase)
    ApiError.raise(raw["Information"]) if raw.key?("Information")

    raw
  end
end
