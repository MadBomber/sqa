# 📦 SQA::Stock

!!! note "Description"
    Represents a stock with price history, metadata, and technical analysis capabilities.
    This is the primary domain object for interacting with stock data.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/stock.rb:14`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L14)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.connection()`

Returns the current Faraday connection for API requests.
Allows injection of custom connections for testing or different configurations.


!!! success "Returns"

    **Type:** `Faraday::Connection`

    

    The current connection instance

??? info "Source Location"
    [`lib/sqa/stock.rb:113`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L113)

---

### `.connection=(conn)`

Sets a custom Faraday connection.
Useful for testing with mocks/stubs or configuring different API endpoints.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `conn` | `Faraday::Connection` | Custom Faraday connection to use |
!!! success "Returns"

    **Type:** `Faraday::Connection`

    

    The connection that was set

??? info "Source Location"
    [`lib/sqa/stock.rb:122`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L122)

---

### `.default_connection()`

Creates the default Faraday connection to Alpha Vantage.


!!! success "Returns"

    **Type:** `Faraday::Connection`

    

    A new connection to Alpha Vantage API

??? info "Source Location"
    [`lib/sqa/stock.rb:129`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L129)

---

### `.reset_connection!()`

Resets the connection to default.
Useful for testing cleanup to ensure fresh state between tests.


!!! success "Returns"

    **Type:** `nil`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:137`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L137)

---

### `.validate_source!(source)`

Normalizes a data source and rejects one with no SQA::DataFrame adapter.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `Symbol, String` | The requested data source |
!!! success "Returns"

    **Type:** `Symbol`

    

    The source as a Symbol

??? info "Source Location"
    [`lib/sqa/stock.rb:146`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L146)

---

### `.top()`

Fetches top gainers, losers, and most actively traded stocks from Alpha Vantage.
Results are cached after the first call.


!!! success "Returns"

    **Type:** `Hashie::Mash`

    

    Object with top_gainers, top_losers, and most_actively_traded arrays
!!! example "Usage Examples"

    ```ruby
    top = SQA::Stock.top
    top.top_gainers.each { |stock| puts "#{stock.ticker}: +#{stock.change_percentage}%" }
    top.top_losers.first.ticker  # => "XYZ"
    ```
??? info "Source Location"
    [`lib/sqa/stock.rb:160`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L160)

---

### `.query_json(params)`

GETs Alpha Vantage's /query with +params+ plus the API key and parses
the JSON body.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `params` | `Hash{String => String}` | Query parameters |
!!! success "Returns"

    **Type:** `Hash`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:169`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L169)

---

### `.reset_top!()`

Resets the cached top gainers/losers data.
Useful for testing or forcing a refresh.


!!! success "Returns"

    **Type:** `nil`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:177`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L177)

---

## 🔨 Instance Methods

### `#data()`


!!! success "Returns"

    **Type:** `SQA::DataFrame::Data`

    

    Stock metadata (ticker, name, exchange, etc.)

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#data=(value)`


!!! success "Returns"

    **Type:** `SQA::DataFrame::Data`

    

    Stock metadata (ticker, name, exchange, etc.)

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#df()`


!!! success "Returns"

    **Type:** `SQA::DataFrame`

    

    Price and volume data as a DataFrame

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#df=(value)`


!!! success "Returns"

    **Type:** `SQA::DataFrame`

    

    Price and volume data as a DataFrame

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#klass()`


!!! success "Returns"

    **Type:** `Class`

    

    The data source class (e.g., SQA::DataFrame::AlphaVantage)

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#klass=(value)`


!!! success "Returns"

    **Type:** `Class`

    

    The data source class (e.g., SQA::DataFrame::AlphaVantage)

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#transformers()`


!!! success "Returns"

    **Type:** `Hash`

    

    Column transformers for data normalization

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#transformers=(value)`


!!! success "Returns"

    **Type:** `Hash`

    

    Column transformers for data normalization

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#strategy()`


!!! success "Returns"

    **Type:** `SQA::Strategy, nil`

    

    Optional trading strategy attached to this stock

??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#strategy=(value)`

Sets the attribute strategy

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute strategy to. |


??? info "Source Location"
    [`lib/sqa/stock.rb:290`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L290)

---

### `#initialize(ticker:, source: = :fmp, store: = nil)`

Creates a new Stock instance and loads or fetches its data.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` | The stock ticker symbol (e.g., 'AAPL', 'MSFT') |
    | `source` | `Symbol, String` | The data source to use, one of SOURCES (:fmp, :yahoo_finance, or
:alpha_vantage; :stooq also exists but stooq.com now requires solving
a JavaScript proof-of-work challenge, so it no longer works from a
plain HTTP client) |
    | `ticker` | `String` | The stock ticker symbol |
    | `source` | `Symbol` | The data source to use |
    | `store` | `SQA::Store::Market, nil` | Persistence layer; defaults to the
configured `sqa.db`. Injectable so a Stock can be tested against a
throwaway database. |
!!! success "Returns"

    **Type:** `Stock`

    

    a new instance of Stock
!!! example "Usage Examples"

    ```ruby
    stock = SQA::Stock.new(ticker: 'AAPL')
    stock = SQA::Stock.new(ticker: 'GOOG', source: :yahoo_finance)
    ```
??? info "Source Location"
    [`lib/sqa/stock.rb:312`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L312)

---

### `#warn_unvalidated_ticker(ticker)`

Warns that +ticker+ could not be validated -- only when nothing is cached
and the result would actually be reported. $VERBOSE is tested first
because SQA::Ticker.valid? can trigger a download of the ticker universe,
and there is no reason to pay for that to build a warning nobody will see.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:332`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L332)

---

### `#store()`

The market store backing this stock.


!!! success "Returns"

    **Type:** `SQA::Store::Market`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:341`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L341)

---

### `#cached?()`

Whether both metadata and prices are already held for this ticker.


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:346`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L346)

---

### `#load_or_create_data()`

Loads existing metadata from the store, or creates a minimal structure and
attempts to fetch an overview from the API.

A stored record with no prices (left by a fetch that failed before
stocks rows were deferred until prices exist) is treated as new, so its
recorded source does not pin the ticker to a source that never worked.
The record is written by #persist_prices once prices are stored.


!!! success "Returns"

    **Type:** `SQA::DataFrame::Data`

    

    The loaded or created metadata

??? info "Source Location"
    [`lib/sqa/stock.rb:357`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L357)

---

### `#create_data()`

Creates a new minimal data structure for the stock.


!!! success "Returns"

    **Type:** `SQA::DataFrame::Data`

    

    The newly created data object

??? info "Source Location"
    [`lib/sqa/stock.rb:375`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L375)

---

### `#update()`

Updates the stock's overview data from the API.
Silently handles errors since overview data is optional.


!!! success "Returns"

    **Type:** `void`

    
!!! example "Usage Examples"

    ```ruby
    stock = SQA::Stock.new(ticker: 'AAPL')
    stock.update  # Fetches latest company overview data
    stock.data.overview['market_capitalization']  # => 2500000000000
    stock.data.overview['pe_ratio']  # => 28.5
    ```
    
    ```ruby
    stock.update  # No error raised if API is unavailable
    # Warning logged but stock remains usable with cached data
    ```
??? info "Source Location"
    [`lib/sqa/stock.rb:394`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L394)

---

### `#merge_fmp_overview(include_executives: = true, include_dividends: = true)`

Enriches the stock's overview with company fundamentals from Financial
Modeling Prep (FMP): executives and dividend history that Alpha Vantage's
OVERVIEW doesn't provide, plus name / sector / industry / P/E / market cap.

FMP values are merged into (and take precedence in) the existing overview
Hash, so this composes with whatever Alpha Vantage already populated.
Requires FMP_API_KEY in the environment.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `include_executives` | `Boolean` | fetch the executives list (1 API call) |
    | `include_dividends` | `Boolean` | fetch dividend history (1 API call) |
!!! success "Returns"

    **Type:** `Hash`

    

    The merged overview
!!! example "Usage Examples"

    ```ruby
    stock = SQA::Stock.new(ticker: 'AAPL')
    stock.merge_fmp_overview
    stock.overview['ceo']          # => "Mr. Timothy D. Cook"
    stock.overview['sector']       # => "Technology"
    stock.overview['executives']   # => [{ "name" => ..., "title" => ... }, ...]
    stock.overview['dividends']    # => [{ "date" => ..., "dividend" => ... }, ...]
    ```
??? info "Source Location"
    [`lib/sqa/stock.rb:422`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L422)

---

### `#save_data()`

Persists the stock's metadata to the market store.


!!! success "Returns"

    **Type:** `String`

    

    The ticker written

??? info "Source Location"
    [`lib/sqa/stock.rb:432`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L432)

---

### `#ticker()`


!!! success "Returns"

    **Type:** `String`

    

    The stock's ticker symbol

??? info "Source Location"
    [`lib/sqa/stock.rb:457`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L457)

---

### `#name()`


!!! success "Returns"

    **Type:** `String, nil`

    

    The company name

??? info "Source Location"
    [`lib/sqa/stock.rb:457`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L457)

---

### `#exchange()`


!!! success "Returns"

    **Type:** `String, nil`

    

    The exchange where the stock trades

??? info "Source Location"
    [`lib/sqa/stock.rb:457`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L457)

---

### `#source()`


!!! success "Returns"

    **Type:** `Symbol`

    

    The data source (one of SOURCES)

??? info "Source Location"
    [`lib/sqa/stock.rb:457`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L457)

---

### `#indicators()`


!!! success "Returns"

    **Type:** `Hash`

    

    Cached indicator values

??? info "Source Location"
    [`lib/sqa/stock.rb:457`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L457)

---

### `#indicators=(value)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Hash` | New indicator values |


??? info "Source Location"
    [`lib/sqa/stock.rb:457`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L457)

---

### `#overview()`


!!! success "Returns"

    **Type:** `Hash, nil`

    

    Company overview data from API

??? info "Source Location"
    [`lib/sqa/stock.rb:457`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L457)

---

### `#update_dataframe()`

Updates the DataFrame with price data.
Loads from cache if available, otherwise fetches from API.
Applies migrations for old data formats and updates with recent data.

Loads price data into {#df} from the store, adopting a legacy CSV or
fetching from the API if the store holds nothing yet.

The column-renaming and adj_close_price migrations that this method used to
perform on every load are gone: the `prices` table names its columns, so
there is no longer a format to sniff.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:474`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L474)

---

### `#stored_or_legacy_rows()`

Rows already in the store, falling back to a legacy CSV adoption.


!!! success "Returns"

    **Type:** `Array<Hash>`

    

    Possibly empty

??? info "Source Location"
    [`lib/sqa/stock.rb:486`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L486)

---

### `#adopt_legacy_csv()`

Adopts a pre-SQLite `<ticker>.csv` from data_dir into the store.

This is what makes upgrading free: the first run after the store landed
finds the old cache and imports it instead of re-fetching history the user
already had. The source file is read, never modified or removed.


!!! success "Returns"

    **Type:** `Array<Hash>`

    

    The rows now held, or [] if there was no legacy file

??? info "Source Location"
    [`lib/sqa/stock.rb:498`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L498)

---

### `#fetch_and_store_prices()`

Fetches full history and writes it to the store.


!!! success "Returns"

    **Type:** `SQA::DataFrame`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:515`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L515)

---

### `#fetch_fresh_dataframe()`

Fetches the full price history from @klass (the requested :source),
falling back to FALLBACK_SOURCE if that fails and it isn't already the
source in use. One source's failure (rate limit, missing key, network)
doesn't necessarily mean the other's will too.


!!! success "Returns"

    **Type:** `SQA::DataFrame`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:533`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L533)

---

### `#fetch_from(source, failures)`

Fetches full history from one source, adopting it when it isn't the
current one. On failure records "source: message" in `failures`.


!!! success "Returns"

    **Type:** `SQA::DataFrame, nil`

    

    nil when the source failed

??? info "Source Location"
    [`lib/sqa/stock.rb:546`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L546)

---

### `#fetch_sources()`


!!! success "Returns"

    **Type:** `Array<Symbol>`

    

    the requested source, then each fallback not already tried

??? info "Source Location"
    [`lib/sqa/stock.rb:557`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L557)

---

### `#source_class(source)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `Symbol` |  |
!!! success "Returns"

    **Type:** `Class`

    

    the SQA::DataFrame adapter for `source`

??? info "Source Location"
    [`lib/sqa/stock.rb:563`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L563)

---

### `#adopt_source(source)`

Makes `source` this stock's source of record -- in memory and in the
store -- after its history was fetched from there. Without this a ticker
whose first fetch fell back would be recorded under the source that
failed, and every later update would ask that source again and append
its price basis onto the fallback's.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `Symbol` |  |
!!! success "Returns"

    **Type:** `Symbol`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:575`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L575)

---

### `#persist_prices(rows)`

Writes rows for this ticker, creating the parent stocks row if the price
data arrived before any metadata did.

Writes the stock's record (with the source its prices really came from)
the first time prices are stored, then the prices.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `rows` | `Array<Hash>` |  |
!!! success "Returns"

    **Type:** `Integer`

    

    Rows written

??? info "Source Location"
    [`lib/sqa/stock.rb:590`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L590)

---

### `#update_the_dataframe()`


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:599`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L599)

---

### `#verbose_warn(message)`

Emits a warning only when Ruby is running verbose ($VERBOSE / -w).

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `message` | `String` |  |
!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:608`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L608)

---

### `#to_s()`

Returns a human-readable string representation of the stock.


!!! success "Returns"

    **Type:** `String`

    

    Summary including ticker, data points count, and date range
!!! example "Usage Examples"

    ```ruby
    stock.to_s  # => "aapl with 252 data points from 2023-01-03 to 2023-12-29"
    ```
??? info "Source Location"
    [`lib/sqa/stock.rb:618`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L618)

---

### `#inspect()`

Returns a human-readable string representation of the stock.
NOTE: CSV data is stored in ascending chronological order (oldest to newest)
This ensures compatibility with TA-Lib indicators which expect arrays in this order


!!! success "Returns"

    **Type:** `String`

    

    Summary including ticker, data points count, and date range
!!! example "Usage Examples"

    ```ruby
    stock.to_s  # => "aapl with 252 data points from 2023-01-03 to 2023-12-29"
    ```
??? info "Source Location"
    [`lib/sqa/stock.rb:623`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L623)

---

### `#merge_overview()`

Fetches and merges company overview data from Alpha Vantage API.
Converts API response keys to snake_case and appropriate data types.


!!! success "Returns"

    **Type:** `Hash`

    

    The merged overview data

??? info "Source Location"
    [`lib/sqa/stock.rb:630`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L630)

---

### `#fetch_overview()`

The raw Alpha Vantage OVERVIEW response for this ticker.


!!! success "Returns"

    **Type:** `Hash`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:638`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L638)

---

### `#update_dataframe_with_recent_data()`

Fetches recent data from API and appends to existing DataFrame.
Only called if should_update? returns true.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:190`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L190)

---

### `#refresh_prices()`

Asks the source for bars since the newest stored one and records the
price check. A failure is only warned about: the cached data stands.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:198`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L198)

---

### `#append_recent_prices()`

Fetches bars since the newest stored one; when any come back, stores
them and reloads @df.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:211`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L211)

---

### `#should_update?(now = Time.now)`

Determines whether the DataFrame should be updated from the API.
Returns false if lazy_update is enabled, the source's API key is
missing, the store already holds the last completed session's bar, or
the source was asked about this ticker within `price_recheck_minutes`.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `now` | `Time` | injectable for tests |
!!! success "Returns"

    **Type:** `Boolean`

    

    true if update should proceed, false otherwise

??? info "Source Location"
    [`lib/sqa/stock.rb:229`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L229)

---

### `#missing_api_key?()`

Whether the source needs an API key that is not configured. Yahoo
Finance needs none.


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:240`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L240)

---

### `#current?(now = Time.now)`

Whether the newest stored bar is the last completed trading session's
(or later), so no newer bar can exist yet.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `now` | `Time` |  |
!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:254`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L254)

---

### `#checked_recently?(now = Time.now)`

Whether this ticker's source was asked for new bars within
`price_recheck_minutes` (by this or another program sharing sqa.db).

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `now` | `Time` |  |
!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:268`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L268)

---

## 📝 Attributes

### 🔄 `data` <small>read/write</small>

### 🔄 `df` <small>read/write</small>

### 🔄 `klass` <small>read/write</small>

### 🔄 `transformers` <small>read/write</small>

### 🔄 `strategy` <small>read/write</small>

