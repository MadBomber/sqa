# 📦 SQA::Ticker

!!! note "Description"
    sqa/lib/sqa/ticker.rb
    
    Stock ticker symbol validation and lookup using the dumbstockapi.com service.
    The ticker universe is downloaded once and kept in the market store's
    `tickers` table, replacing the old scan for `dumbstockapi-*.csv` files in the
    data directory.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/ticker.rb:17`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L17)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.store()`


!!! success "Returns"

    **Type:** `SQA::Store::Market`

    

    The store holding the ticker universe

??? info "Source Location"
    [`lib/sqa/ticker.rb:30`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L30)

---

### `.store=(value)`

Overrides the backing store. Chiefly for tests.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `SQA::Store::Market, nil` |  |


??? info "Source Location"
    [`lib/sqa/ticker.rb:35`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L35)

---

### `.download(country = "US")`

Downloads the ticker universe and replaces the stored snapshot.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `country` | `String` | Country code for ticker list (default: "US") |
!!! success "Returns"

    **Type:** `Integer`

    

    HTTP status code from the download request
!!! example "Usage Examples"

    ```ruby
    SQA::Ticker.download("US")  # => 200
    ```
??? info "Source Location"
    [`lib/sqa/ticker.rb:45`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L45)

---

### `.load()`

Ensures the universe is present, downloading it if the store is empty.

The download is attempted at most once per process: a machine with no
network should answer lookups as "unknown" quickly rather than retrying
on every single validation.


!!! success "Returns"

    **Type:** `Integer`

    

    Number of symbols available

??? info "Source Location"
    [`lib/sqa/ticker.rb:62`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L62)

---

### `.load_from_csv(csv_path)`

Loads ticker data from a CSV file into the store.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `csv_path` | `Pathname, String` | Path to a dumbstockapi-format CSV |
!!! success "Returns"

    **Type:** `Integer`

    

    Number of symbols written

??? info "Source Location"
    [`lib/sqa/ticker.rb:82`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L82)

---

### `.data()`

The whole ticker universe as a Hash, for backward compatibility.

Materializes every symbol; {#lookup} and {#valid?} query the store
directly and should be preferred.


!!! success "Returns"

    **Type:** `Hash{String => Hash}`

    

    Symbol to `{ name:, exchange: }`

??? info "Source Location"
    [`lib/sqa/ticker.rb:92`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L92)

---

### `.lookup(ticker)`

Looks up information for a specific ticker symbol.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String, nil` | Ticker symbol to look up |
!!! success "Returns"

    **Type:** `Hash, nil`

    

    Hash with :name and :exchange keys, or nil if not found
!!! example "Usage Examples"

    ```ruby
    SQA::Ticker.lookup('AAPL')  # => { name: "Apple Inc.", exchange: "NASDAQ" }
    SQA::Ticker.lookup('FAKE')  # => nil
    ```
??? info "Source Location"
    [`lib/sqa/ticker.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L107)

---

### `.valid?(ticker)`

Checks if a ticker symbol is valid (exists in the universe).

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String, nil` | Ticker symbol to validate |
!!! success "Returns"

    **Type:** `Boolean`

    

    true if ticker exists, false otherwise
!!! example "Usage Examples"

    ```ruby
    SQA::Ticker.valid?('AAPL')  # => true
    SQA::Ticker.valid?(nil)     # => false
    ```
??? info "Source Location"
    [`lib/sqa/ticker.rb:126`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L126)

---

### `.reset!()`

Clears the memoized store handle and re-arms the download attempt.
Useful for testing to force a fresh load.


!!! success "Returns"

    **Type:** `nil`

    

??? info "Source Location"
    [`lib/sqa/ticker.rb:137`](https://github.com/madbomber/sqa/blob/main/lib/sqa/ticker.rb#L137)

---

## 📝 Attributes

### 🔄 `store` <small>read/write</small>

