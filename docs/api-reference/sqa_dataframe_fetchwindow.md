# 📦 SQA::DataFrame::FetchWindow

!!! note "Description"
    The window a price source's .recent is asked for: the keywords every
    adapter's .recent(ticker, full:, from_date:) accepts. Unknown keywords
    raise ArgumentError, as a keyword list would.
    
    full      Boolean whether to fetch full available history (truthy) or
                      just a compact recent window (nil/false, the default)
    from_date Date    optional; fetch data strictly AFTER this date (for
                      incremental updates). Overrides full and compact.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/daily_price_source.rb:21`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L21)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#full()`

Returns the value of attribute full


!!! success "Returns"

    **Type:** `Object`

    

    the current value of full

??? info "Source Location"
    [`lib/sqa/data_frame/daily_price_source.rb:21`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L21)

---

### `#from_date()`

Returns the value of attribute from_date


!!! success "Returns"

    **Type:** `Object`

    

    the current value of from_date

??? info "Source Location"
    [`lib/sqa/data_frame/daily_price_source.rb:21`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L21)

---

### `#initialize(full: = nil, from_date: = nil)`


!!! success "Returns"

    **Type:** `FetchWindow`

    

    a new instance of FetchWindow

??? info "Source Location"
    [`lib/sqa/data_frame/daily_price_source.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L22)

---

### `#start_date(compact_days, today: = Date.today)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `compact_days` | `Integer` | calendar days a compact fetch covers |
    | `today` | `Date` |  |
!!! success "Returns"

    **Type:** `Date, nil`

    

    where the request starts: from_date when given,
nil (no lower bound) for full history, else compact_days ago

??? info "Source Location"
    [`lib/sqa/data_frame/daily_price_source.rb:28`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L28)

---

### `#trim(table)`

Excludes the from_date itself (> not >=) so an incremental update that
overlaps the last cached day doesn't reintroduce a duplicate row.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `table` | `SQA::DataFrame::Table` | rows with a "timestamp" column |
!!! success "Returns"

    **Type:** `SQA::DataFrame::Table`

    

    the rows strictly after from_date

??? info "Source Location"
    [`lib/sqa/data_frame/daily_price_source.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L39)

---

## 📝 Attributes

### 👁️ `full` <small>read-only</small>

Returns the value of attribute full

### 👁️ `from_date` <small>read-only</small>

Returns the value of attribute from_date

