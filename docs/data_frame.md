# DataFrame Documentation

## Overview

The `SQA::DataFrame` class is a column-oriented container designed for time series financial data. Its columns live in `SQA::DataFrame::Table`, a small pure-Ruby, immutable columnar table (`lib/sqa/data_frame/table.rb`); each column is an `SQA::DataFrame::Series`. There is no native extension.

## Architecture

The DataFrame system consists of two main components:

### 1. SQA::DataFrame

The main DataFrame class that wraps an `SQA::DataFrame::Table` with SQA-specific convenience methods.

**Location**: `lib/sqa/data_frame.rb`

**Key Features**:
- Wraps a pure-Ruby `SQA::DataFrame::Table` (available as `df.data`)
- Column-based operations (avoid row iterations)
- CSV and JSON import/export
- Automatic column renaming and transformations
- FPL (Future Period Loss/Profit) analysis convenience methods
- Method delegation to the underlying `Table` (`head`, `tail`, `filter`, `sort`, ...)

### 2. SQA::DataFrame::Data

A metadata storage class for stock information, separate from the price/volume data.

**Location**: `lib/sqa/data_frame/data.rb`

**Attributes**:
- `ticker` - Stock symbol (e.g., 'AAPL', 'MSFT')
- `name` - Company name
- `exchange` - Exchange symbol (NASDAQ, NYSE, etc.)
- `source` - Data source (`:alpaca`, `:fmp`, `:yahoo_finance`, `:alpha_vantage`, `:stooq`); `Data.new` defaults to `:alpha_vantage`, while `SQA::Stock` passes its own source (`:alpaca` by default)
- `indicators` - Technical indicators configuration hash
- `overview` - Company overview data (from FMP and/or Alpha Vantage)

**Key Features**:
- Dual initialization: from hash (JSON) or keyword arguments
- JSON serialization with `to_json`
- Used by `SQA::Stock` to hold metadata, which it persists to the `stocks` table of the market store (`sqa.db`) via `SQA::Store.market`
- All attributes are read/write accessible

## Creating DataFrames

### From Data Sources

```ruby
# Using the default source (Alpaca), with automatic fallback to FMP, Yahoo Finance, then Alpha Vantage
stock = SQA::Stock.new(ticker: 'AAPL')
df = stock.df  # SQA::DataFrame instance

# Explicitly choosing a source
stock = SQA::Stock.new(ticker: 'MSFT', source: :yahoo_finance)
df = stock.df
```

### From CSV File

```ruby
# Load a CSV file (first row is the header; numeric-looking fields become Integer/Float)
df = SQA::DataFrame.from_csv_file('path/to/stock_data.csv')

# The underlying SQA::DataFrame::Table is accessible via .data
table = df.data
```

### From JSON File

```ruby
# Load a JSON array of objects, e.g. [{"timestamp": "2024-01-01", "close": 150.0}, ...]
df = SQA::DataFrame.from_json_file('path/to/stock_data.json')
```

### From Array of Hashes

```ruby
data = [
  { date: '2024-01-01', close: 150.0, volume: 1_000_000 },
  { date: '2024-01-02', close: 152.0, volume: 1_200_000 }
]

df = SQA::DataFrame.from_aofh(data)
```

## Working with DataFrames

### Column Access

```ruby
# Get column names
df.columns
# => ["timestamp", "open_price", "high_price", "low_price", "close_price", "adj_close_price", "volume"]

# Access a column (returns SQA::DataFrame::Series, which is Enumerable)
close_prices = df["close_price"]

# Convert to Ruby array
prices_array = df["adj_close_price"].to_a
```

### Basic Operations

```ruby
# Get dimensions
df.size      # Number of rows (also: df.nrows, df.length)
df.ncols     # Number of columns

# Get first/last rows
df.head(10)  # First 10 rows (an SQA::DataFrame::Table)
df.tail(10)  # Last 10 rows

# Column statistics (Series#mean, plus Enumerable#sum/min/max)
df["close_price"].mean
df["volume"].sum
df["close_price"].min
df["close_price"].max
```

### Data Transformation

```ruby
# Rename columns (old name => new name; exact match first, then lowercase match)
mapping = { 'Date' => :timestamp, 'Close' => :close, 'Volume' => :volume }
df.rename_columns!(mapping)

# Apply transformers (keyed by the current column names; nil values are skipped)
transformers = {
  timestamp: ->(val) { Date.parse(val) },
  volume: ->(val) { val.to_i }
}
df.apply_transformers!(transformers)
```

### Appending DataFrames

```ruby
# Combine two DataFrames
df1.append!(df2)  # Modifies df1 in place
df1.concat!(df2)  # Alias for append!

# Append, drop rows with a duplicate timestamp (keeping the first), and sort
# ascending (oldest first, as TA-Lib requires)
df1.concat_and_deduplicate!(df2, sort_column: "timestamp")
```

Both DataFrames must have the same column names, or `append!` raises `ArgumentError`.

### Export

```ruby
# To CSV
df.to_csv('output.csv')
df.write_csv('output.csv')  # Same thing, delegated to Table#write_csv

# To Hash
hash = df.to_h
# => { close: [150.0, 152.0, ...], volume: [1_000_000, 1_200_000, ...] }

# To an array of row hashes (String keys) -- the inverse of from_aofh
rows = df.to_aofh
# => [{ "timestamp" => "2024-01-01", "close" => 150.0, ... }, ...]
```

## FPL Analysis Methods

The DataFrame includes convenience methods for Future Period Loss/Profit analysis:

### Basic FPL Calculation

```ruby
# Calculate min/max future deltas for each point
fpl_data = df.fpl(column: "adj_close_price", fpop: 10)
# => [[min_delta, max_delta], [min_delta, max_delta], ...]
```

### Comprehensive FPL Analysis

```ruby
# Get detailed analysis with risk metrics
analysis = df.fpl_analysis(column: "adj_close_price", fpop: 10)
# => [
#   {
#     min_delta: -2.5,
#     max_delta: 5.3,
#     risk: 7.8,
#     direction: :UNCERTAIN,
#     magnitude: 1.4,
#     interpretation: "UNCERTAIN: 1.4% (±3.9% risk)"
#   },
#   ...
# ]
```

See [FPL Analysis Documentation](advanced/fpop.md) for more details.

## Working with Stock Metadata

### Creating Metadata

```ruby
# From keyword arguments
data = SQA::DataFrame::Data.new(
  ticker: 'AAPL',
  source: :fmp,
  indicators: { rsi: 14, sma: [20, 50] }
)

# From hash (JSON deserialization)
json_data = JSON.parse(File.read('aapl.json'))
data = SQA::DataFrame::Data.new(json_data)
```

### Accessing and Modifying Metadata

```ruby
# Read attributes
data.ticker        # => 'AAPL'
data.source        # => :fmp
data.indicators    # => { rsi: 14, sma: [20, 50] }

# Write attributes
data.name = 'Apple Inc.'
data.exchange = 'NASDAQ'
data.overview = {
  'company' => 'Apple Inc.',
  'sector' => 'Technology',
  'market_cap' => 2_800_000_000_000
}
```

### Persistence

`SQA::Stock` persists its metadata to the market store (`stock.save_data`),
not to a JSON file. For your own use, `Data` round-trips through JSON:

```ruby
# Serialize to JSON
json_string = data.to_json

# Save to file
File.write('aapl.json', data.to_json)

# Load from file
json_data = JSON.parse(File.read('aapl.json'))
data = SQA::DataFrame::Data.new(json_data)
```

## Performance Tips

1. **Work on Columns, Not Rows**: Pull a column out once and work on it, rather than iterating rows
   ```ruby
   # GOOD: one column
   df["close_price"].mean

   # SLOWER: builds a Hash for every row
   df.to_aofh.sum { |row| row["close_price"] } / df.size.to_f
   ```

2. **Use the Table for Row Selection**: `filter` yields each row as a Hash and returns a new `Table`
   ```ruby
   high_volume = df.data.filter { |row| row["volume"] > 1_000_000 }
   high_volume.height  # number of matching rows
   ```

3. **Avoid Unnecessary Array Conversions**: Only convert to arrays when needed
   ```ruby
   # Only convert when passing to external functions
   prices = df["adj_close_price"].to_a
   rsi = SQAI.rsi(prices, period: 14)
   ```

4. **Batch Operations**: Pass mapping and transformers to the constructor instead of separate calls
   ```ruby
   # Renames first, then transforms
   df = SQA::DataFrame.new(raw_data, mapping: mapping, transformers: transformers)
   ```

## Data Sources

`SQA::Stock` defaults to **Alpaca** and automatically falls back to **FMP**,
then **Yahoo Finance**, then **Alpha Vantage**, if the Alpaca fetch fails (rate limit, missing key, network). Each
adapter exposes the same `self.recent(ticker, full:, from_date:)` interface
and returns an `SQA::DataFrame` sorted **ascending** (oldest-first) as TA-Lib
requires.

### Alpaca — default

**Location**: `lib/sqa/data_frame/alpaca.rb` (class `SQA::DataFrame::Alpaca`)

```ruby
SQA::DataFrame::Alpaca.recent('AAPL', full: true)
SQA::DataFrame::Alpaca.recent_many(%w[AAPL MSFT BRK-B], from_date: Date.new(2026, 12, 1))
# => { "AAPL" => #<SQA::DataFrame>, "MSFT" => ..., "BRK-B" => ... }
```

**Requirements / notes**:
- Environment variables: `APCA_API_KEY_ID` and `APCA_API_SECRET_KEY` (free Basic plan)
- Full-market (SIP) daily bars back to 2016; the free plan refuses only the
  last 15 minutes, so each request ends 16 minutes ago
- `recent_many` names up to 100 tickers per request and follows Alpaca's
  page tokens, so a whole store updates in a few requests; tickers with no
  bars are left out of the result
- Bars are split-adjusted, not dividend-adjusted; `:adj_close_price`
  duplicates `:close_price`. Class shares are sent as `BRK.B` and keyed
  back as `BRK-B`
- HTTP 429 raises `RateLimitError`; other refusals raise `ApiError` with
  Alpaca's message

### FMP (Financial Modeling Prep) — fallback

**Location**: `lib/sqa/data_frame/fmp.rb` (class `SQA::DataFrame::Fmp`)

```ruby
SQA::DataFrame::Fmp.recent('AAPL', full: true)
```

**Requirements / notes**:
- Environment variable: `FMP_API_KEY`
- Free tier: ~250 requests/day, up to ~5 years of daily history
- The default until Alpaca replaced it; now the first fallback. Its free
  plan refuses many symbols (HTTP 402)
- No split/dividend-adjusted close; `:adj_close_price` is derived by
  duplicating `:close_price`

### Yahoo Finance — fallback

**Location**: `lib/sqa/data_frame/yahoo_finance.rb` (class `SQA::DataFrame::YahooFinance`)

```ruby
SQA::DataFrame::YahooFinance.recent('AAPL', full: true)
```

**Features / notes**:
- No API key required — calls Yahoo's undocumented `chart` JSON API (the
  same endpoints finance.yahoo.com uses), via a curl cookie/crumb handshake
- Set `YF_COOKIE` / `YF_CRUMB` (from a real browser session) to bypass the
  handshake if Yahoo IP-rate-limits the crumb endpoint (429)
- Unofficial API, so it can break if Yahoo changes their site

### Alpha Vantage

**Location**: `lib/sqa/data_frame/alpha_vantage.rb`

```ruby
SQA::DataFrame::AlphaVantage.recent('AAPL', full: true)
```

**Requirements / notes**:
- Environment variable: `AV_API_KEY` or `ALPHAVANTAGE_API_KEY`
- Free tier: 25 requests/day; `full: true` history is now premium-only, so
  the adapter falls back to compact (~100 trading days) for free keys
- No longer the default because of the restrictive daily quota

### Stooq (not currently usable)

**Location**: `lib/sqa/data_frame/stooq.rb`

stooq.com now serves a JavaScript proof-of-work bot challenge on its CSV
endpoint, so a plain HTTP client can no longer reach it. The adapter is left
in place (and would work again if that challenge is removed) but is not
selectable as a working source today.

## Adding New Data Sources

To add a new data source adapter:

1. Create `lib/sqa/data_frame/my_source.rb`
2. Define class `SQA::DataFrame::MySource`
3. Implement `self.recent(ticker, **options)` method
4. Return an `SQA::DataFrame` (built from an array of row hashes or a hash of column arrays) with SQA's canonical column names
5. Add column mapping if needed
6. Add `:my_source` to `SQA::Stock::SOURCES` (`SQA::Stock.new` rejects any other source) and define `TRANSFORMERS`

For a plain daily-OHLCV source with no adjusted close and a compact/full/
`from_date` fetch window, `extend SQA::DataFrame::DailyPriceSource`
(`lib/sqa/data_frame/daily_price_source.rb`) to inherit a shared `.recent`
template — then you only provide a `COMPACT_DAYS` constant and a private
`.fetch_dataframe(ticker, start_date:)` method. Both the FMP and Stooq
adapters use this mixin.

**Example**:

```ruby
class SQA::DataFrame::MySource
  HEADER_MAPPING = { "date" => :timestamp, "close" => :close_price, "volume" => :volume }
  TRANSFORMERS   = SQA::DataFrame::YahooFinance::TRANSFORMERS

  def self.recent(ticker, full: false, from_date: nil)
    # Fetch rows from your source as an array of hashes
    rows = fetch_from_api(ticker, full:, from_date:)

    # Rename to SQA's column names, then transform values
    SQA::DataFrame.new(rows, mapping: HEADER_MAPPING, transformers: TRANSFORMERS)
  end
end
```

## Common Gotchas

1. **DataFrame vs Table**:
   - `df` is `SQA::DataFrame`
   - `df.data` is `SQA::DataFrame::Table` (pure Ruby, immutable: operations return a new Table)

2. **Column Names**:
   - Column names are stored as strings (`df.columns` returns strings)
   - `df["close_price"]` and `df[:close_price]` both work, but `df.to_h` returns symbol keys and `df.to_aofh` string keys

3. **Method Delegation**:
   - Unknown methods are delegated to `SQA::DataFrame::Table`: `head`, `tail`, `filter`, `sort`, `unique`, `vstack`, `rename`, `with_columns`, `rows`, `shape`, `height`, `width`, `empty?`, `write_csv`
   - There is no `describe`, `select`, or expression API
   - Keyword arguments are not passed through the delegation, so call keyword-taking Table methods on `df.data`: `df.data.sort("timestamp", descending: true)`, `df.data.unique(subset: ["timestamp"])`, `df.data.rows(named: true)`

4. **Indicators Need Arrays**:
   - Extract data with `.to_a` before passing to SQAI/TAI functions
   - Example: `prices = df["close"].to_a`

## Related Documentation

- [FPL Analysis](advanced/fpop.md) - Future Period Loss/Profit utilities
- [Indicators](indicators/index.md) - Technical indicator integration

## Example: Complete Workflow

```ruby
require 'sqa'

SQA.init

# Load stock data
stock = SQA::Stock.new(ticker: 'AAPL')

# Access DataFrame
df = stock.df

# Get price array for indicators
prices = df["adj_close_price"].to_a

# Calculate technical indicators
sma_20 = SQAI.sma(prices, period: 20)
rsi_14 = SQAI.rsi(prices, period: 14)

# FPL analysis
fpl_analysis = df.fpl_analysis(fpop: 10)
high_quality = SQA::FPOP.filter_by_quality(
  fpl_analysis,
  min_magnitude: 5.0,
  max_risk: 25.0
)

# Access stock metadata
puts "Ticker: #{stock.ticker}"
puts "Exchange: #{stock.exchange}"
puts "Source: #{stock.source}"

# Export data
df.to_csv("aapl_prices.csv")
File.write("aapl_metadata.json", stock.data.to_json)
```
