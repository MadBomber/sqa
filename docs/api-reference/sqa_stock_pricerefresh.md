# 🔧 SQA::Stock::PriceRefresh

!!! note "Description"
    Decides whether new bars should be requested for this stock, and fetches
    them. Needs @source, @klass, @df and @ticker plus #store and
    #verbose_warn from the includer.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/stock.rb:185`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L185)

## 🔨 Instance Methods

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

