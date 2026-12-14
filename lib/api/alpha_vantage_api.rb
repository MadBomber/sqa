# alpha_vantage_api.rb

require 'faraday'
require 'json'

# Alpha Vantage API wrapper
# Categories: Market Data, Technical Indicators, Trading, Economic Indicators, Digital/Forex
# See: https://www.alphavantage.co/documentation/
#
# Every endpoint method (AlphaVantageAPI#sma, #rsi, #time_series_daily, ...)
# is generated from the ENDPOINTS table below. Each takes keyword arguments
# only: the endpoint's required keywords must be given, its optional keywords
# fall back to their defaults, and any other keyword raises ArgumentError —
# the same contract a hand-written `def sma(symbol:, interval:, ...)` has.
# Method and parameter names mirror Alpha Vantage's literal API names.

class AlphaVantageAPI
  BASE_URL = 'https://www.alphavantage.co/query'.freeze

  # One Alpha Vantage function: its API name, required keywords and optional
  # keywords with their default values.
  Endpoint = Data.define(:function, :required, :optional) do
    def initialize(function:, required: [], optional: {})
      super
    end

    # Validates the caller's keywords and returns the full query keywords
    # (optional defaults merged under the given values).
    def arguments(given)
      keys = given.keys
      check_missing!(keys)
      check_unknown!(keys)
      optional.merge(given)
    end

    private

    def check_missing!(keys)
      missing = required - keys
      raise ArgumentError, keyword_error('missing', missing) unless missing.empty?
    end

    def check_unknown!(keys)
      unknown = keys - required - optional.keys
      raise ArgumentError, keyword_error('unknown', unknown) unless unknown.empty?
    end

    def keyword_error(kind, names)
      label = names.size > 1 ? 'keywords' : 'keyword'
      "#{kind} #{label}: #{names.map(&:inspect).join(', ')}"
    end
  end

  ENDPOINTS = {
    ad: Endpoint.new('AD', %i[symbol interval]),
    adosc: Endpoint.new('ADOSC', %i[symbol interval fastperiod slowperiod]),
    adx: Endpoint.new('ADX', %i[symbol interval time_period]),
    all_commodities: Endpoint.new('ALL_COMMODITIES', %i[interval]),
    aluminum: Endpoint.new('ALUMINUM', %i[interval]),
    apo: Endpoint.new('APO', %i[symbol interval series_type fastperiod matype]),
    aroon: Endpoint.new('AROON', %i[symbol interval time_period]),
    balance_sheet: Endpoint.new('BALANCE_SHEET', %i[symbol]),
    crypto_intraday: Endpoint.new('CRYPTO_INTRADAY', %i[symbol market interval], { outputsize: nil, datatype: nil }),
    currency_exchange_rate: Endpoint.new('CURRENCY_EXCHANGE_RATE', %i[from_currency to_currency]),
    earnings: Endpoint.new('EARNINGS', %i[symbol]),
    time_series_daily: Endpoint.new('TIME_SERIES_DAILY', %i[symbol], { outputsize: nil, datatype: nil }),
    adxr: Endpoint.new('ADXR', %i[symbol interval time_period]),
    atr: Endpoint.new('ATR', %i[symbol interval time_period]),
    bbands: Endpoint.new('BBANDS', %i[symbol interval time_period series_type nbdevup nbdevdn], { matype: nil }),
    bop: Endpoint.new('BOP', %i[symbol interval]),
    cash_flow: Endpoint.new('CASH_FLOW', %i[symbol]),
    cci: Endpoint.new('CCI', %i[symbol interval time_period]),
    cmo: Endpoint.new('CMO', %i[symbol interval time_period series_type]),
    dema: Endpoint.new('DEMA', %i[symbol interval time_period series_type]),
    dx: Endpoint.new('DX', %i[symbol interval time_period]),
    earnings_calendar: Endpoint.new('EARNINGS_CALENDAR', [], { symbol: nil, horizon: nil }),
    ema: Endpoint.new('EMA', %i[symbol interval time_period series_type]),
    federal_funds_rate: Endpoint.new('FEDERAL_FUNDS_RATE', %i[interval]),
    ht_dcperiod: Endpoint.new('HT_DCPERIOD', %i[symbol interval series_type]),
    ht_dcphase: Endpoint.new('HT_DCPHASE', %i[symbol interval series_type]),
    ht_phasor: Endpoint.new('HT_PHASOR', %i[symbol interval series_type]),
    ht_sine: Endpoint.new('HT_SINE', %i[symbol interval series_type]),
    ht_trendline: Endpoint.new('HT_TRENDLINE', %i[symbol interval series_type]),
    ht_trendmode: Endpoint.new('HT_TRENDMODE', %i[symbol interval series_type]),
    income_statement: Endpoint.new('INCOME_STATEMENT', %i[symbol]),
    aronosc: Endpoint.new('AROONOSC', %i[symbol interval time_period]),
    brent: Endpoint.new('BRENT', %i[interval]),
    coffee: Endpoint.new('COFFEE', %i[interval]),
    copper: Endpoint.new('COPPER', %i[interval]),
    corn: Endpoint.new('CORN', %i[interval]),
    cotton: Endpoint.new('COTTON', %i[interval]),
    cpi: Endpoint.new('CPI', %i[interval]),
    durables: Endpoint.new('DURABLES'),
    inflation: Endpoint.new('INFLATION'),
    ipo_calendar: Endpoint.new('IPO_CALENDAR'),
    kama: Endpoint.new('KAMA', %i[symbol interval time_period series_type]),
    listing_status: Endpoint.new('LISTING_STATUS', [], { date: nil, state: nil }),
    market_status: Endpoint.new('MARKET_STATUS'),
    natural_gas: Endpoint.new('NATURAL_GAS', %i[interval]),
    news_sentiment: Endpoint.new('NEWS_SENTIMENT', %i[tickers], { time_from: nil, limit: nil }),
    nonfarm_payroll: Endpoint.new('NONFARM_PAYROLL'),
    real_gdp: Endpoint.new('REAL_GDP', %i[interval]),
    real_gdp_per_capita: Endpoint.new('REAL_GDP_PER_CAPITA'),
    retail_sales: Endpoint.new('RETAIL_SALES'),
    sugar: Endpoint.new('SUGAR', %i[interval]),
    symbol_search: Endpoint.new('SYMBOL_SEARCH', %i[keywords], { datatype: nil }),
    top_gainers_losers: Endpoint.new('TOP_GAINERS_LOSERS'),
    treasury_yield: Endpoint.new('TREASURY_YIELD', %i[interval maturity]),
    unemployment: Endpoint.new('UNEMPLOYMENT'),
    wheat: Endpoint.new('WHEAT', %i[interval]),
    wti: Endpoint.new('WTI', %i[interval]),
    digital_currency_daily: Endpoint.new('DIGITAL_CURRENCY_DAILY', %i[symbol market], { datatype: 'json' }),
    fx_daily: Endpoint.new('FX_DAILY', %i[from_symbol to_symbol], { outputsize: nil, datatype: 'json' }),
    global_quote: Endpoint.new('GLOBAL_QUOTE', %i[symbol], { datatype: 'json' }),
    time_series_daily_adjusted: Endpoint.new('TIME_SERIES_DAILY_ADJUSTED', %i[symbol], { outputsize: nil, datatype: 'json' }),
    macd: Endpoint.new('MACD', %i[symbol interval series_type],
                       { fastperiod: nil, slowperiod: nil, signalperiod: nil, datatype: 'json' }),
    fx_intraday: Endpoint.new('FX_INTRADAY', %i[from_symbol to_symbol interval], { outputsize: nil, datatype: 'json' }),
    digital_currency_monthly: Endpoint.new('DIGITAL_CURRENCY_MONTHLY', %i[symbol market], { datatype: 'json' }),
    digital_currency_weekly: Endpoint.new('DIGITAL_CURRENCY_WEEKLY', %i[symbol market], { datatype: 'json' }),
    time_series_intraday: Endpoint.new('TIME_SERIES_INTRADAY', %i[symbol interval], { outputsize: nil, datatype: 'json' }),
    time_series_monthly: Endpoint.new('TIME_SERIES_MONTHLY', %i[symbol], { datatype: 'json' }),
    time_series_weekly: Endpoint.new('TIME_SERIES_WEEKLY', %i[symbol], { datatype: 'json' }),
    macd_ext: Endpoint.new('MACDEXT', %i[symbol interval series_type],
                           { fastperiod: nil, slowperiod: nil, signalperiod: nil, matype: nil, datatype: 'json' }),
    rsi: Endpoint.new('RSI', %i[symbol interval time_period series_type], { datatype: 'json' }),
    fx_monthly: Endpoint.new('FX_MONTHLY', %i[from_symbol to_symbol], { datatype: 'json' }),
    fx_weekly: Endpoint.new('FX_WEEKLY', %i[from_symbol to_symbol], { datatype: 'json' }),
    mama: Endpoint.new('MAMA', %i[symbol interval series_type fastlimit slowlimit], { datatype: 'json' }),
    mfi: Endpoint.new('MFI', %i[symbol interval time_period], { datatype: 'json' }),
    midpoint: Endpoint.new('MIDPOINT', %i[symbol interval time_period series_type], { datatype: 'json' }),
    midprice: Endpoint.new('MIDPRICE', %i[symbol interval time_period], { datatype: 'json' }),
    minus_di: Endpoint.new('MINUS_DI', %i[symbol interval time_period], { datatype: 'json' }),
    minus_dm: Endpoint.new('MINUS_DM', %i[symbol interval time_period], { datatype: 'json' }),
    mom: Endpoint.new('MOM', %i[symbol interval time_period series_type], { datatype: 'json' }),
    natr: Endpoint.new('NATR', %i[symbol interval time_period], { datatype: 'json' }),
    obv: Endpoint.new('OBV', %i[symbol interval], { datatype: 'json' }),
    overview: Endpoint.new('OVERVIEW', %i[symbol], { datatype: 'json' }),
    plus_di: Endpoint.new('PLUS_DI', %i[symbol interval time_period], { datatype: 'json' }),
    plus_dm: Endpoint.new('PLUS_DM', %i[symbol interval time_period], { datatype: 'json' }),
    ppo: Endpoint.new('PPO', %i[symbol interval series_type fastperiod], { slowperiod: nil, matype: nil, datatype: 'json' }),
    roc: Endpoint.new('ROC', %i[symbol interval time_period series_type], { datatype: 'json' }),
    rocr: Endpoint.new('ROCR', %i[symbol interval time_period series_type], { datatype: 'json' }),
    stoch: Endpoint.new('STOCH', %i[symbol interval],
                        { fastkperiod: nil, slowkperiod: nil, slowdperiod: nil, slowkmatype: nil, slowdmatype: nil, datatype: 'json' }),
    sar: Endpoint.new('SAR', %i[symbol interval acceleration maximum], { datatype: 'json' }),
    sma: Endpoint.new('SMA', %i[symbol interval time_period series_type], { datatype: 'json' }),
    stochf: Endpoint.new('STOCHF', %i[symbol interval], { fastkperiod: nil, fastdperiod: nil, fastdmatype: nil, datatype: 'json' }),
    t3: Endpoint.new('T3', %i[symbol interval time_period series_type], { datatype: 'json' }),
    tema: Endpoint.new('TEMA', %i[symbol interval time_period series_type], { datatype: 'json' }),
    time_series_monthly_adjusted: Endpoint.new('TIME_SERIES_MONTHLY_ADJUSTED', %i[symbol], { datatype: 'json' }),
    time_series_weekly_adjusted: Endpoint.new('TIME_SERIES_WEEKLY_ADJUSTED', %i[symbol], { datatype: 'json' }),
    trange: Endpoint.new('TRANGE', %i[symbol interval], { datatype: 'json' }),
    trima: Endpoint.new('TRIMA', %i[symbol interval time_period series_type], { datatype: 'json' }),
    trix: Endpoint.new('TRIX', %i[symbol interval time_period series_type], { datatype: 'json' }),
    ultosc: Endpoint.new('ULTOSC', %i[symbol interval], { timeperiod1: nil, timeperiod2: nil, timeperiod3: nil, datatype: 'json' }),
    vwap: Endpoint.new('VWAP', %i[symbol interval], { datatype: 'json' }),
    willr: Endpoint.new('WILLR', %i[symbol interval time_period], { datatype: 'json' }),
    wma: Endpoint.new('WMA', %i[symbol interval time_period series_type], { datatype: 'json' })
  }.freeze

  def initialize(api_key)
    @api_key    = api_key
    @connection = Faraday.new(url: BASE_URL)
  end

  # Calls one Alpha Vantage function. Keyword arguments with nil values are
  # left out of the request.
  def query(function:, **params)
    response = @connection.get { |req| req.params.update(request_params(function, params)) }
    JSON.parse(response.body)
  rescue Faraday::Error => e
    { error: "Failed to retrieve data: #{e.message}" }
  end

  ENDPOINTS.each do |name, endpoint|
    define_method(name) do |**args|
      query(function: endpoint.function, **endpoint.arguments(args))
    end
  end

  private

  # The query-string hash for one request: API key, function and the
  # non-nil keyword arguments, all keyed by String.
  def request_params(function, params)
    base = { 'apikey' => @api_key, 'function' => function }
    params.each_with_object(base) do |(key, value), acc|
      acc[key.to_s] = value if value
    end
  end
end
