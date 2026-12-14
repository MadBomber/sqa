# 📦 SQA::Store::Market

!!! note "Description"
    Persistent store for market data: stock metadata, daily price history,
    and the ticker universe. Backed by `sqa.db`.
    
    Everything here is *derived* data — re-fetchable from an upstream API.
    Deleting this file costs nothing but network calls, which is precisely
    why portfolios live in a separate database ({SQA::Store::Portfolio}).

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/market.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L32)
    
    **Inherits from:** `SQA::Store::Base`

## 🏭 Class Methods

### `.iso_date(value)`

Normalizes a Date, Time, or parseable String to an ISO-8601 date string.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Date, Time, String, nil` |  |
!!! success "Returns"

    **Type:** `String, nil`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:79`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L79)

---

### `.now()`


!!! success "Returns"

    **Type:** `String`

    

    Current UTC timestamp, ISO-8601

??? info "Source Location"
    [`lib/sqa/store/base.rb:89`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L89)

---

## 🔨 Instance Methods

### `#migrations()`

Ordered, append-only DDL batches. See {Base#migrations}.


!!! success "Returns"

    **Type:** `Array<String>`

    

??? info "Source Location"
    [`lib/sqa/store/market.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L42)

---

### `#save_stock(ticker:, source:, name: = nil, exchange: = nil, **documents)`

Inserts or updates a stock's metadata.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` | Canonical (lowercase) ticker symbol |
    | `source` | `Symbol, String` | Data source the prices came from |
    | `name` | `String, nil` | Company name |
    | `exchange` | `String, nil` | Listing exchange |
    | `documents` | `Hash` | the JSON columns, each optional (nil means {}):
:overview (company overview) and :indicators (cached indicator
config). Any other keyword raises ArgumentError. |
!!! success "Returns"

    **Type:** `String`

    

    The ticker written

??? info "Source Location"
    [`lib/sqa/store/market.rb:99`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L99)

---

### `#stock(ticker)`

Fetches a stock's metadata, decoding the JSON columns.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `Hash, nil`

    

    Metadata with symbolized :overview/:indicators, or nil

??? info "Source Location"
    [`lib/sqa/store/market.rb:122`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L122)

---

### `#stock_tickers()`


!!! success "Returns"

    **Type:** `Array<String>`

    

    Every ticker with a stocks row, alphabetically

??? info "Source Location"
    [`lib/sqa/store/market.rb:133`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L133)

---

### `#stock?(ticker)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/store/market.rb:137`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L137)

---

### `#delete_stock(ticker)`

Removes a stock and (via ON DELETE CASCADE) all of its prices.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `Integer`

    

    Rows deleted from stocks

??? info "Source Location"
    [`lib/sqa/store/market.rb:143`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L143)

---

### `#save_prices(ticker, rows)`

Inserts or updates daily price rows for a ticker.

Existing (ticker, date) rows are overwritten rather than duplicated, so
re-importing overlapping history is idempotent — the deduplication that
SQA::Stock#concat_and_deduplicate! performs in memory becomes a
property of the primary key.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
    | `rows` | `Array<Hash>` | Rows keyed by {PRICE_COLUMNS} names (String or Symbol) |
!!! success "Returns"

    **Type:** `Integer`

    

    Number of rows written

??? info "Source Location"
    [`lib/sqa/store/market.rb:161`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L161)

---

### `#prices(ticker, from: = nil, to: = nil)`

Daily prices in ascending date order — the oldest-first ordering TA-Lib
requires. The composite primary key clusters rows this way already, so
no sort is performed at read time.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
    | `from` | `Date, String, nil` | Inclusive lower bound |
    | `to` | `Date, String, nil` | Inclusive upper bound |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

??? info "Source Location"
    [`lib/sqa/store/market.rb:197`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L197)

---

### `#price_count(ticker)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `Integer`

    

    Number of price rows held for the ticker

??? info "Source Location"
    [`lib/sqa/store/market.rb:216`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L216)

---

### `#coverage(ticker)`

The date range held for a ticker, without scanning the rows.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `Hash{Symbol => String, nil}`

    

    `{ first:, last:, count: }`

??? info "Source Location"
    [`lib/sqa/store/market.rb:222`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L222)

---

### `#last_price_date(ticker)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `String, nil`

    

    Most recent date held, ISO-8601

??? info "Source Location"
    [`lib/sqa/store/market.rb:233`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L233)

---

### `#record_price_check(ticker, at: = Time.now)`

Records that the ticker's price source was just asked for new bars.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
    | `at` | `Time` |  |
!!! success "Returns"

    **Type:** `String`

    

    The ticker written

??? info "Source Location"
    [`lib/sqa/store/market.rb:243`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L243)

---

### `#price_checked_at(ticker)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `Time, nil`

    

    When the ticker's price source was last asked, or nil if never

??? info "Source Location"
    [`lib/sqa/store/market.rb:251`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L251)

---

### `#replace_tickers(rows)`

Replaces the ticker universe wholesale — it is a snapshot, not an
accumulation, so a symbol delisted upstream must disappear here too.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `rows` | `Array<Hash>` | Keyed by symbol (or ticker), name, exchange,
country, is_etf |
!!! success "Returns"

    **Type:** `Integer`

    

    Number of symbols written

??? info "Source Location"
    [`lib/sqa/store/market.rb:265`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L265)

---

### `#ticker(symbol)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `symbol` | `String` |  |
!!! success "Returns"

    **Type:** `Hash, nil`

    

??? info "Source Location"
    [`lib/sqa/store/market.rb:286`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L286)

---

### `#tickers()`

The whole ticker universe. Prefer {#ticker} or {#valid_ticker?} for a
single lookup — those are indexed and do not materialize ~7,000 rows.


!!! success "Returns"

    **Type:** `Array<Hash>`

    

??? info "Source Location"
    [`lib/sqa/store/market.rb:292`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L292)

---

### `#valid_ticker?(symbol)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `symbol` | `String` |  |
!!! success "Returns"

    **Type:** `Boolean`

    

    Whether the symbol appears in the ticker universe

??? info "Source Location"
    [`lib/sqa/store/market.rb:296`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L296)

---

### `#ticker_count()`


!!! success "Returns"

    **Type:** `Integer`

    

    Size of the ticker universe

??? info "Source Location"
    [`lib/sqa/store/market.rb:299`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L299)

---

### `#path()`


!!! success "Returns"

    **Type:** `Pathname`

    

    Absolute path to the SQLite database file

??? info "Source Location"
    [`lib/sqa/store/base.rb:24`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L24)

---

### `#db()`


!!! success "Returns"

    **Type:** `SQLite3::Database`

    

    The open connection

??? info "Source Location"
    [`lib/sqa/store/base.rb:27`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L27)

---

### `#initialize(path)`

Opens (creating if necessary) the database and brings its schema up to
date.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `path` | `String, Pathname` | Path to the SQLite file |
!!! success "Returns"

    **Type:** `Base`

    

    a new instance of Base

??? info "Source Location"
    [`lib/sqa/store/base.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L33)

---

### `#schema_version()`


!!! success "Returns"

    **Type:** `Integer`

    

    The schema version currently recorded in the file

??? info "Source Location"
    [`lib/sqa/store/base.rb:52`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L52)

---

### `#closed?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L55)

---

### `#close()`

Closes the connection. Safe to call more than once.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L60)

---

### `#transaction()`

Runs a block inside a transaction, joining an outer transaction rather
than nesting (SQLite has no nested transactions).


!!! success "Returns"

    **Type:** `Object`

    

    the block's value

??? info "Source Location"
    [`lib/sqa/store/base.rb:69`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L69)

---

## 📝 Attributes

