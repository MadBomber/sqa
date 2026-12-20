# API Reference

Complete API documentation for SQA classes and modules.

!!! tip "Auto-Generated API Documentation"
    For detailed API documentation with all methods, parameters, and return values, see the **[Complete API Reference](../api-reference/index.md)** - automatically generated from YARD comments with the same Material theme!

## Quick Navigation

| Class | Description |
|-------|-------------|
| [SQA Module](#sqa-module) | Main module, initialization, configuration |
| [SQA::Stock](#sqastock) | Stock data management |
| [SQA::DataFrame](#sqadataframe) | Columnar time series container |
| [SQA::Strategy](#sqastrategy) | Trading strategy framework |
| [SQA::Portfolio](#sqaportfolio) | Position and trade tracking |
| [SQA::Backtest](#sqabacktest) | Strategy simulation |
| [SQA::Config](#sqaconfig) | Configuration management |
| [SQAI/SQA::TAI](#sqai-indicators) | Technical indicators |

---

## SQA Module

Main module containing initialization and global accessors.

### Module Methods

#### `SQA.init(argv = ARGV)`

Initializes the SQA library. Should be called once at application startup.

```ruby
SQA.init
```

It expands a leading `~` in `config.data_dir` (so set a `~` path before calling `init`). The `argv` argument is accepted for compatibility but currently has no effect (there is no CLI to parse it); set options through `SQA.config` instead.

**Returns:** `SQA::Config` - The configuration instance

#### `SQA.config`

Returns the current configuration object.

```ruby
SQA.config.data_dir = "/Users/you/my_data"  # use a full path; ~ is only expanded by SQA.init
SQA.config.debug = true
SQA.config.lazy_update = true               # use stored prices, don't ask a source for new bars
```

**Returns:** `SQA::Config`

#### `SQA.data_dir`

Returns the data directory as a Pathname.

```ruby
path = SQA.data_dir  # => #<Pathname:/Users/you/sqa_data>
```

**Returns:** `Pathname`

#### `SQA.av_api_key`

Returns the Alpha Vantage API key from the `AV_API_KEY` or `ALPHAVANTAGE_API_KEY` environment variable. `SQA.av_api_key = key` sets it programmatically.

```ruby
key = SQA.av_api_key
```

**Returns:** `String`
**Raises:** `SQA::ConfigurationError` if not set

#### `SQA.fmp_api_key`

Returns the Financial Modeling Prep API key from the `FMP_API_KEY` environment variable (needed by the `:fmp` price source, the first fallback, and by `SQA::FMP`). `SQA.fmp_api_key = key` sets it programmatically.

```ruby
key = SQA.fmp_api_key
```

**Returns:** `String`
**Raises:** `SQA::ConfigurationError` if not set

#### `SQA.debug?` / `SQA.verbose?`

Check if debug or verbose mode is enabled.

```ruby
puts "Debug mode" if SQA.debug?
```

**Returns:** `Boolean`

---

## SQA::Stock

Represents a stock with historical data and metadata.

### Constructor

#### `SQA::Stock.new(ticker:, source: :fmp, store: nil)`

Creates a new Stock instance. Metadata and daily prices are read from the SQLite market store (`SQA::Store.market`, `sqa.db` in `SQA.data_dir`); new bars are fetched from the source when the store is behind (unless `SQA.config.lazy_update` is true). If the source fails, `FALLBACK_SOURCES` (`:yahoo_finance`, then `:alpha_vantage`) are tried in order.

```ruby
stock = SQA::Stock.new(ticker: 'AAPL')
stock = SQA::Stock.new(ticker: 'MSFT', source: :yahoo_finance)
```

**Parameters:**
- `ticker` (String) - Stock ticker symbol
- `source` (Symbol) - Data source, one of `SQA::Stock::SOURCES`: `:fmp`, `:yahoo_finance`, `:alpha_vantage`, `:stooq` (Stooq is currently unreachable)
- `store` (SQA::Store::Market, nil) - Persistence layer; defaults to `SQA::Store.market`

**Raises:** `SQA::BadParameterError` for an unknown source; `SQA::DataFetchError` if data cannot be fetched and nothing is stored

### Instance Attributes

| Attribute | Type | Description |
|-----------|------|-------------|
| `ticker` | String | Stock symbol (lowercase) |
| `name` | String | Company name |
| `exchange` | String | Exchange (NASDAQ, NYSE, etc.) |
| `source` | Symbol | Data source used |
| `df` | SQA::DataFrame | Price/volume DataFrame |
| `data` | SQA::DataFrame::Data | Stock metadata |
| `indicators` | Hash | Cached indicator values |
| `overview` | Hash | Company overview from API |

### Instance Methods

#### `#to_s` / `#inspect`

Returns human-readable string representation.

```ruby
stock.to_s  # => "aapl with 1258 data points from 2019-11-09 to 2024-11-08"
```

#### `#update`

Updates the stock's overview from Alpha Vantage's `OVERVIEW` endpoint. Errors are only warned about, since the overview is optional.

#### `#merge_fmp_overview(include_executives: true, include_dividends: true)`

Merges company fundamentals from FMP (name, sector, CEO, executives, dividends, ...) into `overview`. Requires `FMP_API_KEY`.

#### `#save_data`

Persists metadata to the `stocks` table of the market store.

### Class Methods

#### `SQA::Stock.top`

Fetches top gainers, losers, and most actively traded stocks from Alpha Vantage (needs an Alpha Vantage key). The result is cached; `SQA::Stock.reset_top!` clears it.

```ruby
top = SQA::Stock.top
top.top_gainers.each { |s| puts s.ticker }
top.top_losers.first
top.most_actively_traded
```

**Returns:** `Hashie::Mash` with three arrays

#### `SQA::Stock.connection` / `SQA::Stock.connection=`

Get or set the Faraday connection used for Alpha Vantage requests (`top`, `update`). `SQA::Stock.reset_connection!` restores the default.

```ruby
# For testing with mocks
SQA::Stock.connection = mock_connection
```

---

## SQA::DataFrame

Column-oriented container for time series data, backed by the pure-Ruby, immutable `SQA::DataFrame::Table`. Unknown methods are delegated to the Table (`head`, `tail`, `filter`, `sort`, ...). See [DataFrame API](dataframe.md) for details.

### Constructor

#### `SQA::DataFrame.new(raw_data = nil, mapping: {}, transformers: {})`

Creates a new DataFrame instance.

```ruby
df = SQA::DataFrame.new(data, mapping: { "Close" => "close_price" })
```

### Instance Attributes

| Attribute | Type | Description |
|-----------|------|-------------|
| `data` | SQA::DataFrame::Table | Underlying columnar table |

### Instance Methods

#### `#columns` / `#keys` / `#vectors`

Returns column names.

```ruby
df.columns  # => ["timestamp", "open_price", "high_price", ...]
```

#### `#[](column_name)`

Access a column (delegates to the Table). Returns an `SQA::DataFrame::Series`; call `.to_a` for an Array.

```ruby
prices = df["adj_close_price"].to_a
```

#### `#size` / `#nrows` / `#length`

Returns number of rows.

```ruby
df.size  # => 1258
```

#### `#ncols`

Returns number of columns.

#### `#to_csv(path)`

Writes DataFrame to CSV file.

```ruby
df.to_csv("output.csv")
```

#### `#to_h`

Converts to Ruby Hash.

```ruby
hash = df.to_h
# => { timestamp: [...], close_price: [...], ... }
```

#### `#to_aofh`

Returns the rows as an array of hashes with String keys (the inverse of `from_aofh`).

```ruby
df.to_aofh.first
# => { "timestamp" => "2024-01-01", "open_price" => 150.1, ... }
```

#### `#append!(other_df)` / `#concat!(other_df)`

Appends another DataFrame in place.

#### `#concat_and_deduplicate!(other_df, sort_column: "timestamp", descending: false)`

Appends, removes duplicates, and sorts. Enforces ascending order for TA-Lib compatibility.

#### `#rename_columns!(mapping)`

Renames columns according to mapping.

```ruby
df.rename_columns!({ "open" => "open_price", "close" => "close_price" })
```

#### `#apply_transformers!(transformers)`

Applies transformer functions to columns.

```ruby
df.apply_transformers!({ "volume" => ->(v) { v.to_i } })
```

#### `#fpl(column: "adj_close_price", fpop: 14)`

Calculates Future Period Loss/Profit.

```ruby
fpl_data = df.fpl(column: "adj_close_price", fpop: 10)
```

#### `#fpl_analysis(column: "adj_close_price", fpop: 14)`

FPL analysis with risk metrics. Returns one Hash per bar with `:min_delta`, `:max_delta`, `:risk`, `:direction`, `:magnitude` and `:interpretation`.

### Class Methods

#### `SQA::DataFrame.load(source:, mapping: {}, transformers: {})`

Loads DataFrame from CSV file.

```ruby
df = SQA::DataFrame.load(source: "path/to/data.csv")
```

#### `SQA::DataFrame.from_aofh(aofh, mapping: {}, transformers: {})`

Creates DataFrame from array of hashes.

```ruby
data = [{ "date" => "2024-01-01", "price" => 100.0 }]
df = SQA::DataFrame.from_aofh(data)
```

#### `SQA::DataFrame.from_csv_file(source, mapping: {}, transformers: {})`

Creates DataFrame from CSV file (like `load`, with a positional path).

#### `SQA::DataFrame.from_json_file(source, mapping: {}, transformers: {})`

Creates DataFrame from a JSON file holding an array of objects.

---

## SQA::Strategy

Framework for managing trading strategies.

### Constructor

#### `SQA::Strategy.new`

Creates a new Strategy manager with empty collection.

```ruby
strategy = SQA::Strategy.new
```

### Instance Attributes

| Attribute | Type | Description |
|-----------|------|-------------|
| `strategies` | Array<Method> | Collection of strategy methods |

### Instance Methods

#### `#add(strategy)`

Adds a trading strategy.

```ruby
strategy.add(SQA::Strategy::RSI)
strategy.add(MyModule.method(:custom_trade))
```

**Parameters:**
- `strategy` (Class or Method) - Strategy to add

**Raises:** `BadParameterError` if not Class or Method

#### `#execute(vector)`

Executes all strategies with given data.

```ruby
signals = strategy.execute(vector)
# => [:buy, :hold, :sell]
```

**Parameters:**
- `vector` (OpenStruct) - Data for strategy analysis

**Returns:** `Array<Symbol>` - Array of `:buy`, `:sell`, or `:hold`

#### `#auto_load(except: [:common], only: [])`

Auto-loads strategy files from strategy directory.

```ruby
strategy.auto_load(only: [:rsi, :macd])
strategy.auto_load(except: [:random])
```

#### `#available`

Lists all available strategy classes.

```ruby
strategy.available
# => [SQA::Strategy::RSI, SQA::Strategy::MACD, ...]
```

### Strategy Interface

All strategy classes must implement:

```ruby
class SQA::Strategy::MyStrategy
  def self.trade(vector)
    # Returns :buy, :sell, or :hold
  end
end
```

---

## SQA::Portfolio

Track positions and calculate P&L.

### Constructor

#### `SQA::Portfolio.new(initial_cash: 10_000.0, commission: 0.0)`

```ruby
portfolio = SQA::Portfolio.new(initial_cash: 10_000, commission: 1.0)
```

### Instance Attributes

| Attribute | Type | Description |
|-----------|------|-------------|
| `cash` | Float | Available cash balance |
| `positions` | Hash | Ticker → `SQA::Portfolio::Position` (`shares`, `avg_cost`, `total_cost`) |
| `trades` | Array | Trade history (`SQA::Portfolio::Trade` structs) |

### Instance Methods

#### `#buy(ticker, shares:, price:, date: Date.today)`

Purchases shares.

```ruby
portfolio.buy('AAPL', shares: 10, price: 150.0)
```

#### `#sell(ticker, shares:, price:, date: Date.today)`

Sells shares.

```ruby
portfolio.sell('AAPL', shares: 5, price: 160.0)
```

#### `#value(current_prices)`

Calculates total portfolio value.

```ruby
total = portfolio.value({ 'AAPL' => 165.0 })
```

**Parameters:**
- `current_prices` (Hash) - Ticker → current price

---

## SQA::Backtest

Simulate strategies on historical data.

### Constructor

#### `SQA::Backtest.new(stock:, strategy:, start_date: nil, end_date: nil, initial_capital: 10_000.0, commission: 0.0, position_size: :all_cash)`

`strategy` may be a strategy class (anything with `.trade(vector)`), an `SQA::Strategy` instance, or a callable that receives the price history.

```ruby
backtest = SQA::Backtest.new(
  stock: stock,
  strategy: SQA::Strategy::RSI,
  initial_capital: 10_000,
  commission: 1.0
)
```

### Instance Methods

#### `#run`

Executes the backtest simulation.

```ruby
results = backtest.run
```

**Returns:** `SQA::Backtest::Results` with metrics (`results.to_h` returns them all, `results.summary` a printable report):

| Metric | Description |
|--------|-------------|
| `total_return` | Total return as a fraction (0.155 = 15.5%) |
| `annualized_return` | Annualized return as a fraction |
| `sharpe_ratio` | Risk-adjusted return (risk-free rate 0) |
| `max_drawdown` | Largest peak-to-trough decline, as a fraction |
| `total_trades` | Number of completed (sell) trades |
| `winning_trades` / `losing_trades` | Counts of profitable / losing round trips |
| `win_rate` | Fraction of profitable trades (0.6 = 60%) |
| `average_win` / `average_loss` | Average P&L of winning / losing round trips |
| `profit_factor` | Total wins ÷ total losses |
| `start_date` / `end_date` | Backtest window |
| `initial_capital` / `final_value` | Starting and ending portfolio value |

---

## SQA::Config

Configuration management built on the `myway_config` gem (`SQA::Config < MywayConfig::Base`). Values resolve, lowest to highest priority, from the bundled defaults (`lib/sqa/config/defaults.yml`), `~/.config/sqa/sqa.yml`, `./config/sqa.yml`, `SQA_*` environment variables (e.g. `SQA_DATA_DIR`), and programmatic values.

### Properties

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `data_dir` | String | `~/sqa_data` | Data storage directory |
| `database_filename` | String | `sqa.db` | Market store (SQLite), relative to `data_dir` |
| `portfolio_database_filename` | String | `portfolio.db` | Portfolio store (SQLite), relative to `data_dir` |
| `portfolio_filename` | String | `portfolio.csv` | Portfolio CSV for import/export |
| `trades_filename` | String | `trades.csv` | Trades CSV for import/export |
| `log_level` | Symbol | `:info` | Log level |
| `debug` | Boolean | `false` | Debug mode |
| `verbose` | Boolean | `false` | Verbose output |
| `lazy_update` | Boolean | `false` | Skip API updates; use stored prices |
| `price_recheck_minutes` | Integer | `30` | Minutes before asking a source again about a ticker (0 disables) |
| `plotting_library` | Symbol | `:gruff` | Plotting library |

### Instance Methods

#### `#debug?` / `#verbose?`

Check mode flags.

#### `#from_file`

Loads configuration from the file named by `config_file` (YAML, TOML, or JSON).

#### `#dump_file`

Saves configuration to the file named by `config_file`; the format follows its extension.

### Class Methods

#### `SQA::Config.reset`

Builds a fresh configuration and assigns it to `SQA.config`.

#### `SQA::Config.initialized?`

Check if config has been initialized (true once `reset` has run, which happens when `sqa` is required).

---

## SQAI Indicators

All indicators from TA-Lib via the `sqa-tai` gem.

### Common Usage

```ruby
prices = stock.df["adj_close_price"].to_a

# Moving Averages
sma = SQAI.sma(prices, period: 20)
ema = SQAI.ema(prices, period: 12)

# Momentum
rsi = SQAI.rsi(prices, period: 14)
macd, signal, hist = SQAI.macd(prices,
  fast_period: 12,
  slow_period: 26,
  signal_period: 9
)

# Volatility
upper, middle, lower = SQAI.bbands(prices, period: 20)

high  = stock.df["high_price"].to_a
low   = stock.df["low_price"].to_a
close = stock.df["close_price"].to_a
atr = SQAI.atr(high, low, close, period: 14)
```

### List All Indicators

```ruby
SQAI.methods.grep(/^[a-z]/).sort
# => [:accbands, :ad, :adosc, :adx, :adxr, :ai, ...]
```

See [Technical Indicators](../indicators/index.md) for complete reference.

---

## Error Classes

### SQA::DataFetchError

Raised when unable to fetch data from API or file.

```ruby
begin
  stock = SQA::Stock.new(ticker: 'INVALID')
rescue SQA::DataFetchError => e
  puts e.message
  puts e.original_error  # Wrapped exception
end
```

### SQA::ConfigurationError

Raised for invalid or missing configuration.

```ruby
begin
  key = SQA.av_api_key
rescue SQA::ConfigurationError => e
  puts "API key not set"
end
```

### SQA::BadParameterError

Raised for invalid method parameters.

```ruby
begin
  strategy.add("not a class")
rescue SQA::BadParameterError
  puts "Invalid strategy type"
end
```

### ApiError

Raised when an external API returns an error response (top-level class, not namespaced). `SQA::Stock` catches it to try its fallback sources.

### RateLimitError

Subclass of `ApiError`, raised on an HTTP 429 and while a source (Yahoo Finance) is in its cool-down period.

### NotImplemented

Raised for unimplemented features.

---

## Introspection

Use Ruby introspection to explore the API:

```ruby
# List instance methods
SQA::Stock.instance_methods(false)

# List class methods
SQA::Stock.methods(false)

# Check method signature
SQA::Stock.instance_method(:initialize).parameters

# List available indicators
SQAI.methods.grep(/^[a-z]/).sort
```
