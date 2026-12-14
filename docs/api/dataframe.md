# DataFrame API Reference

## Overview

`SQA::DataFrame` is a column-oriented container for time series financial data. Its columns live in `SQA::DataFrame::Table`, a small pure-Ruby, immutable columnar table; each column is an `SQA::DataFrame::Series`. There is no native extension (the former `polars-df` dependency has been removed).

The DataFrame system consists of two main components:

1. **SQA::DataFrame** - The main wrapper class with financial data convenience methods
2. **SQA::DataFrame::Data** - Metadata storage for stock information (separate from price data)

## Architecture

### The Table

`SQA::DataFrame::Table` (`lib/sqa/data_frame/table.rb`) provides:
- **Pure Ruby**: named, equal-length columns of plain Ruby values; nothing to compile
- **Immutability**: every operation (`sort`, `filter`, `unique`, `vstack`, `rename`, `with_columns`, `head`, `tail`) returns a new Table, so one can be handed around without defensive copies
- **CSV type inference**: `Table.read_csv` turns integer- and float-looking fields into `Integer`/`Float` and empty fields into `nil`

### Wrapper Benefits

`SQA::DataFrame` wraps the Table to provide:
- Financial data-specific convenience methods
- Consistent column naming across data sources
- FPL (Future Period Loss/Profit) analysis methods
- Seamless integration with SQA workflows
- Method delegation to the underlying `Table`

## Class: SQA::DataFrame

**Location**: `lib/sqa/data_frame.rb`

### Instance Attributes

```ruby
df.data  # => SQA::DataFrame::Table - The underlying columnar table
```

Direct access to the Table. `data` is read/write: assign a new Table to replace the frame's contents.

### Class Methods

#### `.new(raw_data = nil, mapping: {}, transformers: {})`

Creates a new DataFrame instance with optional column mapping and transformations.

**Parameters:**
- `raw_data` (Hash of column arrays, Array of row hashes, `SQA::DataFrame::Table`, nil) - Initial data
- `mapping` (Hash) - Column name mappings `{ "source_name" => :target_name }`
- `transformers` (Hash) - Value transformation lambdas `{ column: ->(v) { transform(v) } }`

**Returns:** `SQA::DataFrame` instance

**Important:** Columns are renamed FIRST, then transformers are applied. Transformers receive renamed column names.

**Example:**
```ruby
# From array of hashes
data = [
  { 'Date' => '2024-01-01', 'Close' => '150.5' },
  { 'Date' => '2024-01-02', 'Close' => '152.3' }
]

mapping = { 'Date' => :timestamp, 'Close' => :close_price }
transformers = { close_price: ->(v) { v.to_f } }

df = SQA::DataFrame.new(data, mapping: mapping, transformers: transformers)
```

#### `.load(source:, mapping: {}, transformers: {})`

Loads a DataFrame from a CSV file with optional transformations.

**Parameters:**
- `source` (String, Pathname) - Path to CSV file
- `mapping` (Hash) - Column name mappings (usually empty for data exported by `#to_csv`)
- `transformers` (Hash) - Value transformations (usually empty for data exported by `#to_csv`)

**Returns:** `SQA::DataFrame` instance

**Note:** For CSV files written by `#to_csv`, transformers and mapping should typically be empty since transformations were already applied when the data was first fetched. (Price history itself is stored in the SQLite market store, not in CSV files.)

**Example:**
```ruby
# Load a CSV file written by #to_csv (no transformations needed)
df = SQA::DataFrame.load(source: "aapl_prices.csv")

# Load with migration transformations
df = SQA::DataFrame.load(
  source: "old_data.csv",
  mapping: { 'date' => :timestamp },
  transformers: { volume: ->(v) { v.to_i } }
)
```

#### `.from_csv_file(source, mapping: {}, transformers: {})`

Same as `.load`, but takes the path as a positional argument.

**Example:**
```ruby
df = SQA::DataFrame.from_csv_file('stock_data.csv')
```

#### `.from_json_file(source, mapping: {}, transformers: {})`

Loads DataFrame from JSON file containing array of hashes.

**Parameters:**
- `source` (String, Pathname) - Path to JSON file
- `mapping` (Hash) - Column name mappings
- `transformers` (Hash) - Value transformations

**Returns:** `SQA::DataFrame` instance

**Example:**
```ruby
# JSON format: [{"date": "2024-01-01", "price": 150.5}, ...]
df = SQA::DataFrame.from_json_file('prices.json')
```

#### `.from_aofh(aofh, mapping: {}, transformers: {})`

Creates DataFrame from Array of Hashes (AOFH).

**Parameters:**
- `aofh` (Array<Hash>) - Array of hash records
- `mapping` (Hash) - Column name mappings
- `transformers` (Hash) - Value transformations

**Returns:** `SQA::DataFrame` instance

**Example:**
```ruby
data = [
  { date: '2024-01-01', price: 150.5, volume: 1000000 },
  { date: '2024-01-02', price: 152.0, volume: 1100000 }
]

df = SQA::DataFrame.from_aofh(data)
```

### Instance Methods

#### Column Operations

##### `#columns`

Returns array of column names.

**Returns:** `Array<String>`

**Example:**
```ruby
df.columns
# => ["timestamp", "open_price", "high_price", "low_price",
#     "close_price", "adj_close_price", "volume"]
```

##### `#keys`

Alias for `#columns`.

##### `#vectors`

Alias for `#columns`.

##### `#[](column_name)`

Access column data (delegated to `Table#[]`).

**Parameters:**
- `column_name` (String, Symbol) - Name of column

**Returns:** `SQA::DataFrame::Series` - an immutable, Enumerable column with `to_a`, `size`, `[]`, `last`, `mean`, `map_elements` and `alias`

**Raises:** `KeyError` if there is no such column

**Example:**
```ruby
# Get close prices
close_series = df["close_price"]

# Convert to array
prices = df["close_price"].to_a
# => [150.5, 152.0, 151.5, ...]
```

##### `#rename_columns!(mapping)`

Renames columns in place according to mapping.

**Parameters:**
- `mapping` (Hash) - Hash of old_name => new_name mappings

**Returns:** `nil` (modifies in place)

**Important:**
- Normalizes symbol keys to strings
- Tries exact match first, then lowercase match
- New names are converted to strings

**Example:**
```ruby
mapping = { 'Open' => :open_price, 'Close' => :close_price }
df.rename_columns!(mapping)
```

##### `#apply_transformers!(transformers)`

Applies transformation functions to columns in place.

**Parameters:**
- `transformers` (Hash) - Hash of column_name => lambda mappings

**Returns:** `nil` (modifies in place)

**Example:**
```ruby
transformers = {
  volume: ->(v) { v.to_i },
  close_price: ->(v) { v.to_f.round(2) }
}
df.apply_transformers!(transformers)
```

**Note:** `nil` values stay `nil` without reaching the lambda. A transformer for a column that does not exist raises `KeyError`.

#### Dimension Methods

##### `#size`

Returns number of rows.

**Returns:** `Integer`

**Aliases:** `#nrows`, `#length`

**Example:**
```ruby
df.size      # => 250
df.nrows     # => 250
df.length    # => 250
```

##### `#ncols`

Returns number of columns.

**Returns:** `Integer`

**Example:**
```ruby
df.ncols  # => 7
```

#### Data Combination

##### `#append!(other_df)`

Appends another DataFrame's rows to this one.

**Parameters:**
- `other_df` (SQA::DataFrame) - DataFrame to append

**Returns:** `nil` (modifies in place)

**Raises:** `ArgumentError` if the two frames have different column names; `RuntimeError` if the resulting row count doesn't match expected

**Aliases:** `#concat!`

**Example:**
```ruby
# Combine two DataFrames
df1.append!(df2)

# Verify
puts df1.size  # => original size + df2 size
```

##### `#concat_and_deduplicate!(other_df, sort_column: "timestamp", descending: false)`

Appends another DataFrame, drops rows whose `sort_column` value repeats an earlier row (keeping the first), and sorts by `sort_column`. This is the preferred way to merge new price data into existing data.

**Parameters:**
- `other_df` (SQA::DataFrame) - DataFrame to merge in
- `sort_column` (String) - Column used for deduplication and sorting
- `descending` (Boolean) - If true, a warning is printed and ascending (oldest-first) order is used anyway, as TA-Lib requires

**Example:**
```ruby
df.concat_and_deduplicate!(new_df)
prices = df["adj_close_price"].to_a  # ascending, ready for SQAI
```

#### Export Methods

##### `#to_csv(path_to_file)`

Writes DataFrame to CSV file.

**Parameters:**
- `path_to_file` (String, Pathname) - Destination file path

**Returns:** `nil`

**Example:**
```ruby
df.to_csv("aapl_backup.csv")
```

##### `#to_h`

Converts DataFrame to Hash with symbolized keys.

**Returns:** `Hash` - Column name symbols to arrays

**Example:**
```ruby
df.to_h
# => {
#   timestamp: ["2024-01-01", "2024-01-02", ...],
#   close_price: [150.5, 152.0, ...],
#   volume: [1000000, 1100000, ...]
# }
```

##### `#to_aofh`

Returns the rows as an array of hashes with String keys -- the inverse of `.from_aofh`.

**Returns:** `Array<Hash{String => Object}>`

**Example:**
```ruby
df.to_aofh.first
# => { "timestamp" => "2024-01-01", "open_price" => 150.1, ..., "volume" => 1000000 }
```

#### FPL Analysis Methods

##### `#fpl(column: "adj_close_price", fpop: 14)`

Calculates Future Period Loss/Profit for each data point.

**Parameters:**
- `column` (String, Symbol) - Price column name
- `fpop` (Integer) - Future Period of Performance (days to look ahead)

**Returns:** `Array<Array<Float, Float>>` - Array of [min_delta, max_delta] pairs

**Example:**
```ruby
# Look 10 days into the future
fpl_data = df.fpl(column: "adj_close_price", fpop: 10)
# => [[-2.5, 5.3], [-1.2, 3.8], ...]
```

##### `#fpl_analysis(column: "adj_close_price", fpop: 14)`

Comprehensive FPL analysis with risk metrics and direction classification.

**Parameters:**
- `column` (String, Symbol) - Price column name
- `fpop` (Integer) - Future Period of Performance

**Returns:** `Array<Hash>` - Array of analysis hashes

**Hash Keys:**
- `:min_delta` - Minimum future price change %
- `:max_delta` - Maximum future price change %
- `:risk` - Volatility range (`max_delta - min_delta`)
- `:direction` - `:UP`, `:DOWN`, `:UNCERTAIN`, or `:FLAT`
- `:magnitude` - Average expected movement %
- `:interpretation` - Human-readable summary

**Example:**
```ruby
analysis = df.fpl_analysis(column: "adj_close_price", fpop: 10)

analysis.first
# => {
#   min_delta: -2.5,
#   max_delta: 5.3,
#   risk: 7.8,
#   direction: :UNCERTAIN,
#   magnitude: 1.4,
#   interpretation: "UNCERTAIN: 1.4% (±3.9% risk)"
# }

# Filter high-quality opportunities
filtered = SQA::FPOP.filter_by_quality(
  analysis,
  min_magnitude: 5.0,
  max_risk: 25.0,
  directions: [:UP]
)
```

#### Delegation to Table

Any method not defined on `SQA::DataFrame` that `SQA::DataFrame::Table` responds to is delegated to it. Table operations return a new `Table` (not an `SQA::DataFrame`) and leave the frame unchanged.

**Example:**
```ruby
df.head(10)                                    # First 10 rows (a Table)
df.tail(5)                                     # Last 5 rows (a Table)
df.shape                                       # => [rows, columns]
df.filter { |row| row["volume"] > 1_000_000 }  # Rows where the block is true
df.sort("timestamp")                           # Stable sort, nils last

# Methods that take keyword arguments must be called on df.data:
# delegation does not currently pass keywords through
df.data.sort("timestamp", descending: true)
df.data.unique(subset: ["timestamp"], keep: "first")
df.data.rows(named: true)                      # Array of row hashes
df.write_csv("out.csv")                        # Same as df.to_csv

# Add a computed column: build a Series and assign the new Table back
change = df["close_price"].to_a.zip(df["open_price"].to_a).map { |c, o| c - o }
df.data = df.data.with_columns(SQA::DataFrame::Series.new("daily_change", change))
```

The full Table API is `columns`, `height`, `width`, `shape`, `empty?`, `[]`, `to_h`, `rows`, `with_columns`, `rename`, `vstack`, `filter`, `unique`, `sort`, `head`, `tail`, `write_csv`, and the class method `Table.read_csv(source, types: {})`. There is no `describe`, `select`, or expression API.

### Class Helper Methods

These utility methods are primarily used internally by data source adapters.

#### `.generate_mapping(keys)`

Generates column name mapping from source keys to underscored symbols.

**Parameters:**
- `keys` (Array) - Array of column names

**Returns:** `Hash` - Mapping hash

**Example:**
```ruby
keys = ['Open', 'High', 'Low', 'Close']
mapping = SQA::DataFrame.generate_mapping(keys)
# => { "Open" => :open, "High" => :high, "Low" => :low, "Close" => :close }
```

#### `.underscore_key(key)`

Converts a key to underscored, lowercase symbol.

**Parameters:**
- `key` (String, Symbol) - Key to convert

**Returns:** `Symbol`

**Example:**
```ruby
SQA::DataFrame.underscore_key('AdjClose')    # => :adj_close
SQA::DataFrame.underscore_key('OpenPrice')   # => :open_price
```

**Alias:** `.sanitize_key`

#### `.normalize_keys(hash, adapter_mapping: {})`

Normalizes hash keys to underscored symbols.

**Parameters:**
- `hash` (Hash) - Hash to normalize
- `adapter_mapping` (Hash) - Optional custom mappings

**Returns:** `Hash` - Hash with normalized keys

#### `.rename(hash, mapping)`

Renames hash keys according to mapping.

**Parameters:**
- `hash` (Hash) - Hash to modify
- `mapping` (Hash) - Key mappings

**Returns:** `Hash` - Modified hash

#### `.is_date?(value)`

Checks if value looks like a date string (YYYY-MM-DD format).

**Parameters:**
- `value` (String) - Value to check

**Returns:** `Boolean`

**Example:**
```ruby
SQA::DataFrame.is_date?("2024-01-01")  # => true
SQA::DataFrame.is_date?("150.5")       # => false
```

---

## Class: SQA::DataFrame::Data

**Location**: `lib/sqa/data_frame/data.rb`

A metadata storage class for stock information, completely separate from the price/volume DataFrame.

### Attributes

All attributes are read/write accessible via `attr_accessor`:

- `ticker` (String) - Stock symbol (e.g., 'AAPL', 'MSFT')
- `name` (String) - Company name
- `exchange` (String) - Exchange symbol (NASDAQ, NYSE, etc.)
- `source` (Symbol) - Data source (`:fmp`, `:yahoo_finance`, `:alpha_vantage`, `:stooq`)
- `indicators` (Hash) - Technical indicators configuration
- `overview` (Hash) - Company overview data (from FMP and/or Alpha Vantage)

### Instance Methods

#### `.new(data_hash = nil, ticker: nil, name: nil, exchange: nil, source: :alpha_vantage, indicators: {}, overview: {})`

Dual initialization constructor supporting both hash and keyword arguments. From a hash, String or Symbol keys are accepted, a String `source` becomes a Symbol, and a missing `source` defaults to `:alpha_vantage`. (`SQA::Stock` always passes its own source, `:fmp` by default.)

**From Hash (JSON deserialization):**
```ruby
json_data = JSON.parse(File.read('aapl.json'))
data = SQA::DataFrame::Data.new(json_data)
```

**From Keyword Arguments:**
```ruby
data = SQA::DataFrame::Data.new(
  ticker: 'AAPL',
  source: :fmp,
  indicators: { rsi: 14, sma: [20, 50] }
)
```

#### `#to_json(*args)`

Serializes metadata to JSON string.

**Returns:** `String` - JSON representation

**Example:**
```ruby
json_string = data.to_json
File.write('aapl.json', json_string)
```

#### `#to_h`

Converts metadata to Hash.

**Returns:** `Hash` - Hash representation

**Example:**
```ruby
hash = data.to_h
# => {
#   ticker: 'AAPL',
#   name: 'Apple Inc.',
#   exchange: 'NASDAQ',
#   source: :fmp,
#   indicators: { rsi: 14 },
#   overview: { ... }
# }
```

### Usage in SQA::Stock

`SQA::Stock` holds its metadata in a `DataFrame::Data` (`stock.data`) and its prices in an `SQA::DataFrame` (`stock.df`). Both are persisted in the SQLite market store (`SQA::Store.market`, `sqa.db` in `SQA.data_dir`): metadata in the `stocks` table, daily bars in the `prices` table.

**Persistence Pattern:**
```ruby
stock = SQA::Stock.new(ticker: 'AAPL')

stock.data       # => SQA::DataFrame::Data (ticker, name, exchange, source, ...)
stock.save_data  # writes the metadata to the stocks table

# The store returns a stored record as a Hash that Data.new accepts
SQA::DataFrame::Data.new(SQA::Store.market.stock('aapl'))
```

---

## Data Source Adapters

Every adapter exposes `.recent(ticker, full: false, from_date: nil)` and returns an `SQA::DataFrame` with the columns `timestamp`, `open_price`, `high_price`, `low_price`, `close_price`, `adj_close_price`, `volume`, sorted **ascending** (oldest first) as TA-Lib requires. `full:` asks for the full available history instead of a compact recent window; `from_date:` (a `Date`) returns only rows strictly after that date, for incremental updates. `SQA::Stock` uses FMP by default and falls back to Yahoo Finance, then Alpha Vantage. All of them need the network.

### FMP Adapter (default)

**Location**: `lib/sqa/data_frame/fmp.rb`

**Class:** `SQA::DataFrame::Fmp` (not to be confused with `SQA::FMP`, the company-fundamentals client)

- Environment variable: `FMP_API_KEY`
- A compact fetch covers the last 200 calendar days (`COMPACT_DAYS`)
- FMP has no separate adjusted close, so `adj_close_price` is a copy of `close_price`
- Uses the shared `SQA::DataFrame::DailyPriceSource` `.recent` template

```ruby
df = SQA::DataFrame::Fmp.recent('AAPL', full: true)
```

### Alpha Vantage Adapter

**Location**: `lib/sqa/data_frame/alpha_vantage.rb`

**Class:** `SQA::DataFrame::AlphaVantage`

#### Constants

```ruby
# Standard column headers (same object as YahooFinance::HEADERS)
HEADERS = [
  :timestamp,       # 0
  :open_price,      # 1
  :high_price,      # 2
  :low_price,       # 3
  :close_price,     # 4
  :adj_close_price, # 5
  :volume           # 6
]

# Maps Alpha Vantage CSV columns to standard headers
HEADER_MAPPING = {
  "timestamp" => HEADERS[0],  # :timestamp
  "open"      => HEADERS[1],  # :open_price
  "high"      => HEADERS[2],  # :high_price
  "low"       => HEADERS[3],  # :low_price
  "close"     => HEADERS[4],  # :close_price
  "volume"    => HEADERS[6]   # :volume
}

# Value transformations applied after renaming (same object as YahooFinance::TRANSFORMERS)
TRANSFORMERS = {
  HEADERS[1] => ->(v) { v.to_f.round(3) },  # :open_price
  HEADERS[2] => ->(v) { v.to_f.round(3) },  # :high_price
  HEADERS[3] => ->(v) { v.to_f.round(3) },  # :low_price
  HEADERS[4] => ->(v) { v.to_f.round(3) },  # :close_price
  HEADERS[6] => ->(v) { v.to_i }            # :volume
}
```

#### `.recent(ticker, full: false, from_date: nil)`

Fetches daily prices from Alpha Vantage's `TIME_SERIES_DAILY` CSV endpoint.

**Parameters:**
- `ticker` (String) - Stock symbol
- `full` (Boolean) - If true, asks for full history (`outputsize=full`); otherwise compact (about the last 100 trading days)
- `from_date` (Date, nil) - Keep only rows strictly after this date

**Returns:** `SQA::DataFrame` - Wrapped DataFrame with standardized columns

**Requirements:**
- Environment variable: `AV_API_KEY` or `ALPHAVANTAGE_API_KEY`
- Free tier: 25 requests/day. `outputsize=full` is premium-only; when a free key is refused it, the adapter falls back to compact

**Important:** Alpha Vantage doesn't provide separate adjusted close, so `close_price` is duplicated as `adj_close_price` for compatibility.

**Example:**
```ruby
# Fetch recent 100 days
df = SQA::DataFrame::AlphaVantage.recent('AAPL')

# Fetch full history
df = SQA::DataFrame::AlphaVantage.recent('AAPL', full: true)

# Fetch rows after a specific date
df = SQA::DataFrame::AlphaVantage.recent('AAPL', from_date: Date.new(2024, 1, 1))
```

### Yahoo Finance Adapter

**Location**: `lib/sqa/data_frame/yahoo_finance.rb`

**Class:** `SQA::DataFrame::YahooFinance`

#### Constants

```ruby
HEADERS = [
  :timestamp,       # 0
  :open_price,      # 1
  :high_price,      # 2
  :low_price,       # 3
  :close_price,     # 4
  :adj_close_price, # 5
  :volume           # 6
]

# Shared by every daily price adapter (adj_close_price is omitted
# because not every source provides one)
TRANSFORMERS = {
  HEADERS[1] => ->(v) { v.to_f.round(3) },  # :open_price
  HEADERS[2] => ->(v) { v.to_f.round(3) },  # :high_price
  HEADERS[3] => ->(v) { v.to_f.round(3) },  # :low_price
  HEADERS[4] => ->(v) { v.to_f.round(3) },  # :close_price
  HEADERS[6] => lambda(&:to_i)              # :volume
}

COMPACT_DAYS = 200
```

There is no `HEADER_MAPPING`: rows are built directly with the `HEADERS` names.

#### `.recent(ticker, full: false, from_date: nil)`

Fetches daily bars from Yahoo Finance's undocumented `chart` JSON API (the same endpoint finance.yahoo.com uses).

**Parameters:**
- `ticker` (String) - Stock symbol
- `full` (Boolean) - Full available history instead of the last `COMPACT_DAYS` calendar days
- `from_date` (Date, nil) - Keep only rows strictly after this date

**Returns:** `SQA::DataFrame` - Wrapped DataFrame with standardized columns, including Yahoo's real `adj_close_price`

**Notes:**
- No API key; a cookie/crumb handshake is done automatically (set `YF_COOKIE` / `YF_CRUMB` to supply your own)
- After an HTTP 429 every Yahoo call raises `RateLimitError` (an `ApiError`) for `RATE_LIMIT_COOLDOWN` (15 minutes)
- Unofficial API, so it can break if Yahoo changes it

**Example:**
```ruby
df = SQA::DataFrame::YahooFinance.recent('AAPL')
df = SQA::DataFrame::YahooFinance.recent('AAPL', full: true)
```

### Creating Custom Adapters

To add a new data source:

1. Create `lib/sqa/data_frame/my_source.rb`
2. Define constants: `HEADERS`, `HEADER_MAPPING`, `TRANSFORMERS` (`SQA::Stock` reads `TRANSFORMERS`)
3. Implement `.recent(ticker, full: false, from_date: nil)` class method
4. **MUST** return `SQA::DataFrame`, sorted ascending by `timestamp`
5. Raise `ApiError` on source errors so `SQA::Stock`'s fallback can catch them
6. Add `:my_source` to `SQA::Stock::SOURCES` (`SQA::Stock.new` rejects any other source)

A plain daily-OHLCV source with no adjusted close can instead `extend SQA::DataFrame::DailyPriceSource` and supply only a `COMPACT_DAYS` constant and a private `.fetch_dataframe(ticker, start_date:)` (see `fmp.rb`).

**Example Template:**
```ruby
class SQA::DataFrame::MySource
  HEADERS = [
    :timestamp,
    :open_price,
    :high_price,
    :low_price,
    :close_price,
    :adj_close_price,
    :volume
  ]

  HEADER_MAPPING = {
    "date" => HEADERS[0],
    "open" => HEADERS[1],
    # ... map source columns to standard headers
  }

  TRANSFORMERS = {
    HEADERS[1] => ->(v) { v.to_f.round(3) },
    HEADERS[6] => ->(v) { v.to_i }
  }

  def self.recent(ticker, full: false, from_date: nil)
    # 1. Fetch CSV text from API/source
    csv_text = fetch_from_source(ticker, full:, from_date:)

    # 2. Parse it into a Table
    table = SQA::DataFrame::Table.read_csv(StringIO.new(csv_text))

    # 3. MUST wrap in SQA::DataFrame with mapping and transformers
    sqa_df = SQA::DataFrame.new(
      table,
      mapping: HEADER_MAPPING,
      transformers: TRANSFORMERS
    )

    # 4. Add any missing columns if needed
    # Example: a source with no adjusted close
    data = sqa_df.data
    data = data.with_columns(data["close_price"].alias("adj_close_price"))

    # 5. Sort ascending (oldest first) and return the wrapped DataFrame
    sqa_df.data = data.sort("timestamp")
    sqa_df
  end
end
```

---

## Usage Examples

### Basic Workflow

```ruby
require 'sqa'

SQA.init

# Load stock (from the market store; fetches from FMP by default, falling back to Yahoo Finance, then Alpha Vantage)
stock = SQA::Stock.new(ticker: 'AAPL')

# Access DataFrame
df = stock.df

# Get dimensions
puts "Rows: #{df.size}, Columns: #{df.ncols}"
# => Rows: 250, Columns: 7

# Get column names
puts df.columns.join(", ")
# => timestamp, open_price, high_price, low_price, close_price, adj_close_price, volume

# Extract price array for indicators
prices = df["adj_close_price"].to_a

# Calculate technical indicators (via sqa-tai gem)
sma_20 = SQAI.sma(prices, period: 20)
rsi_14 = SQAI.rsi(prices, period: 14)

puts "Current Price: #{prices.last}"
puts "20-day SMA: #{sma_20.last}"
puts "14-day RSI: #{rsi_14.last}"
```

### Working with the Table Directly

```ruby
# Access the underlying Table
table = df.data

# Filter rows with a block (each row is a Hash)
high_volume = table.filter { |row| row["volume"] > 10_000_000 }
puts high_volume.height

# Calculate statistics (Series#mean, plus Enumerable)
avg_close = table["close_price"].mean
max_high = table["high_price"].max
total_volume = table["volume"].sum

# Add a computed column (Tables are immutable: assign the result back)
change = table["close_price"].to_a.zip(table["open_price"].to_a).map { |c, o| c - o }
df.data = table.with_columns(SQA::DataFrame::Series.new("daily_change", change))
```

### FPL Analysis Workflow

```ruby
# Get FPL analysis
fpl_analysis = df.fpl_analysis(column: "adj_close_price", fpop: 10)

# Find high-quality opportunities
opportunities = SQA::FPOP.filter_by_quality(
  fpl_analysis,
  min_magnitude: 5.0,    # At least 5% expected move
  max_risk: 25.0,        # Max 25% risk range
  directions: [:UP]      # Only upward moves
)

puts "Found #{opportunities.size} high-quality opportunities"

opportunities.each_with_index do |opp, idx|
  puts "\nOpportunity ##{idx + 1}:"
  puts "  Expected Move: #{opp[:magnitude].round(2)}%"
  puts "  Risk: #{opp[:risk].round(2)}%"
  puts "  Direction: #{opp[:direction]}"
  puts "  Range: #{opp[:min_delta].round(2)}% to #{opp[:max_delta].round(2)}%"
end
```

### Data Export and Import

```ruby
# Export to CSV
df.to_csv("aapl_prices.csv")

# Export to JSON (an array of row objects, the format from_json_file reads)
File.write("aapl_prices.json", df.to_aofh.to_json)

# Load from CSV
df = SQA::DataFrame.load(source: "aapl_prices.csv")

# Load from JSON
df = SQA::DataFrame.from_json_file("aapl_prices.json")
```

### Combining DataFrames

```ruby
# Load historical data
historical_df = SQA::DataFrame.load(source: "aapl_historical.csv")

# Fetch recent updates (network)
recent_df = SQA::DataFrame::YahooFinance.recent('AAPL')

# Combine, dropping overlapping dates and keeping oldest-first order
historical_df.concat_and_deduplicate!(recent_df)

# Save updated dataset
historical_df.to_csv("aapl_updated.csv")
```

---

## Performance Considerations

### 1. Use Column Operations

**Good:**
```ruby
# Work on one column
avg = df["close_price"].mean
```

**Bad:**
```ruby
# Builds a Hash for every row (slow)
avg = df.to_aofh.sum { |row| row["close_price"] } / df.size.to_f
```

### 2. Minimize Array Conversions

Only convert to arrays when necessary (e.g., passing to external functions):

```ruby
# Only convert for indicators
prices = df["adj_close_price"].to_a
rsi = SQAI.rsi(prices, period: 14)

# Series#mean works without an explicit conversion
avg = df["adj_close_price"].mean
```

### 3. Batch Operations

Combine operations when possible:

```ruby
# Apply all transformations at once
df = SQA::DataFrame.new(
  raw_data,
  mapping: mapping,
  transformers: transformers
)

# Instead of separate calls
df.rename_columns!(mapping)
df.apply_transformers!(transformers)
```

### 4. Chain Table Operations

Each Table operation returns a new Table, so they chain:

```ruby
result = df.data
  .filter { |row| row["volume"] > 1_000_000 }
  .sort("timestamp")
  .head(100)
```

### 5. Avoid Repeated Column Access

Cache column data if used multiple times:

```ruby
# Good: cache the series
close_prices = df["close_price"]
avg = close_prices.mean
max = close_prices.max
min = close_prices.min

# Bad: repeated access
avg = df["close_price"].mean
max = df["close_price"].max
min = df["close_price"].min
```

---

## Common Gotchas

### 1. DataFrame vs Table

```ruby
df        # => SQA::DataFrame (wrapper)
df.data   # => SQA::DataFrame::Table (underlying data, pure Ruby, immutable)
```

Use `df.data` for direct Table operations.

### 2. Column Names are Strings

```ruby
df.columns         # => ["timestamp", "open_price", ...] (Strings)
df["close_price"]  # preferred
df[:close_price]   # also works: the name is converted with to_s

df.to_h.keys       # => [:timestamp, ...]  (Symbols)
df.to_aofh.first   # => { "timestamp" => ..., ... }  (Strings)
```

### 3. Transformers Expect Renamed Columns

Order matters in initialization:
1. Columns are renamed FIRST
2. Then transformers are applied

Transformers receive the NEW column names, not the original names.

```ruby
mapping = { 'Close' => :close_price }
transformers = { close_price: ->(v) { v.to_f } }  # Use renamed name

df = SQA::DataFrame.new(data, mapping: mapping, transformers: transformers)
```

### 4. Indicators Need Arrays

All SQAI/TAI indicator functions require Ruby arrays:

```ruby
# Correct
prices = df["adj_close_price"].to_a
rsi = SQAI.rsi(prices, period: 14)

# Wrong
rsi = SQAI.rsi(df["adj_close_price"], period: 14)  # Series not supported
```

### 5. Method Delegation

Unknown methods are delegated to `SQA::DataFrame::Table`, and Table methods return a Table, not an `SQA::DataFrame`:

```ruby
# These work via delegation
df.head(10)   # => SQA::DataFrame::Table
df.shape      # => [rows, columns]

# These do not exist
df.describe   # NoMethodError
```

### 6. CSV Round-Trip Considerations

When loading CSV files you exported, don't reapply transformers:

```ruby
# First time: transformers applied by the adapter
df = SQA::DataFrame::AlphaVantage.recent('AAPL')
df.to_csv("aapl.csv")

# Later: don't reapply transformers (already applied)
df = SQA::DataFrame.load(source: "aapl.csv")
# NOT: load(source: "aapl.csv", transformers: SQA::DataFrame::AlphaVantage::TRANSFORMERS)
```

### 7. Data Source Return Types

All data source adapters MUST return `SQA::DataFrame`, not a raw `Table` or Array:

```ruby
# Correct
def self.recent(ticker, **)
  rows = fetch_data(ticker)                   # Array of row hashes
  SQA::DataFrame.new(rows, mapping: MAPPING)  # Wrap it!
end

# Wrong
def self.recent(ticker, **)
  fetch_data(ticker)  # Returns raw rows
end
```

---

## History

- **2024-11:** `SQA::DataFrame::Data` was added for stock metadata; all adapters were made to return `SQA::DataFrame`; `.load` was added; `rename_columns!` started normalizing keys to strings; and column renaming was moved ahead of transformers.
- **2026-11:** The `polars-df` dependency was removed. Columns now live in the pure-Ruby `SQA::DataFrame::Table`, and `df.data` is a Table rather than a `Polars::DataFrame`. (`DATAFRAME_ARCHITECTURE_REVIEW.md` predates this change.)

---

## Related Documentation

- [FPL Analysis](../advanced/fpop.md) - Future Period Loss/Profit utilities
- [Technical Indicators](../indicators/index.md) - SQAI/TAI integration
- [Data Sources](../data-sources/index.md) - FMP, Yahoo Finance, and Alpha Vantage

---

## Complete Example

```ruby
require 'sqa'

# Initialize
SQA.init

# Load stock data
stock = SQA::Stock.new(ticker: 'AAPL')
df = stock.df

puts "=== Stock Information ==="
puts "Ticker: #{stock.ticker}"
puts "Exchange: #{stock.exchange}"
puts "Source: #{stock.source}"
puts "Data Points: #{df.size}"

puts "\n=== Price Data ==="
prices = df["adj_close_price"].to_a
puts "Current Price: $#{prices.last.round(2)}"
puts "52-Week High: $#{prices.max.round(2)}"
puts "52-Week Low: $#{prices.min.round(2)}"

puts "\n=== Technical Indicators ==="
sma_20 = SQAI.sma(prices, period: 20)
sma_50 = SQAI.sma(prices, period: 50)
rsi_14 = SQAI.rsi(prices, period: 14)

puts "20-day SMA: $#{sma_20.last.round(2)}"
puts "50-day SMA: $#{sma_50.last.round(2)}"
puts "14-day RSI: #{rsi_14.last.round(2)}"

puts "\n=== FPL Analysis ==="
fpl_analysis = df.fpl_analysis(column: "adj_close_price", fpop: 10)
latest = fpl_analysis.last

puts "10-Day Forecast:"
puts "  Direction: #{latest[:direction]}"
puts "  Expected Move: #{latest[:magnitude].round(2)}%"
puts "  Risk: #{latest[:risk].round(2)}%"
puts "  Range: #{latest[:min_delta].round(2)}% to #{latest[:max_delta].round(2)}%"

# Export data
df.to_csv("aapl_export.csv")
File.write("aapl_metadata.json", stock.data.to_json)

puts "\n=== Export Complete ==="
puts "Data saved to aapl_export.csv"
puts "Metadata saved to aapl_metadata.json"
```

---

**See Also:**
- [Getting Started Guide](../getting-started/quick-start.md)
- [Examples Directory](https://github.com/MadBomber/sqa/tree/main/examples)
- [Contributing Guide](../contributing/index.md)
