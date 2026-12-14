# 🔧 SQA::Stock::ClassMethods

!!! note "Description"
    Class-level API: the shared Faraday connection, source validation and
    the cached top movers. Extended into SQA::Stock.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/stock.rb:108`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L108)

## 🔨 Instance Methods

### `#connection()`

Returns the current Faraday connection for API requests.
Allows injection of custom connections for testing or different configurations.


!!! success "Returns"

    **Type:** `Faraday::Connection`

    

    The current connection instance

??? info "Source Location"
    [`lib/sqa/stock.rb:113`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L113)

---

### `#connection=(conn)`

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

### `#default_connection()`

Creates the default Faraday connection to Alpha Vantage.


!!! success "Returns"

    **Type:** `Faraday::Connection`

    

    A new connection to Alpha Vantage API

??? info "Source Location"
    [`lib/sqa/stock.rb:129`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L129)

---

### `#reset_connection!()`

Resets the connection to default.
Useful for testing cleanup to ensure fresh state between tests.


!!! success "Returns"

    **Type:** `nil`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:137`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L137)

---

### `#validate_source!(source)`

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

### `#top()`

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

### `#query_json(params)`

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

### `#reset_top!()`

Resets the cached top gainers/losers data.
Useful for testing or forcing a refresh.


!!! success "Returns"

    **Type:** `nil`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:177`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L177)

---

## 📝 Attributes

