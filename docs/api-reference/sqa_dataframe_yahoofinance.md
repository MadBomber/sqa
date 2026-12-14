# 📦 SQA::DataFrame::YahooFinance

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/yahoo_finance.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L33)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.cookie()`

Returns the value of attribute cookie.




??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L81)

---

### `.cookie=(value)`

Sets the attribute cookie

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute cookie to. |


??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L81)

---

### `.crumb()`

Returns the value of attribute crumb.




??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L81)

---

### `.crumb=(value)`

Sets the attribute crumb

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute crumb to. |


??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L81)

---

### `.auth_at()`

Returns the value of attribute auth_at.




??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L81)

---

### `.auth_at=(value)`

Sets the attribute auth_at

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute auth_at to. |


??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L81)

---

### `.rate_limited_until()`


!!! success "Returns"

    **Type:** `Time, nil`

    

    when the current rate-limit cool-down ends

??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:84`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L84)

---

### `.rate_limited_until=(value)`


!!! success "Returns"

    **Type:** `Time, nil`

    

    when the current rate-limit cool-down ends

??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:84`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L84)

---

### `.rate_limited!(now = Time.now)`

Starts a cool-down: every request fails at once until it ends.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `now` | `Time` |  |
!!! success "Returns"

    **Type:** `Time`

    

    when the cool-down ends

??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:90`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L90)

---

### `.cooling_down?(now = Time.now)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `now` | `Time` |  |
!!! success "Returns"

    **Type:** `Boolean`

    

    true while a cool-down is running

??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:96`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L96)

---

### `.check_rate_limit!(now = Time.now)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `now` | `Time` |  |
!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:104`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L104)

---

### `.recent(ticker, **window)`

Get recent daily data from Yahoo Finance.

ticker    String  the security to retrieve (e.g. "AAPL")
window    Hash    full: (full available history rather than the last
                  COMPACT_DAYS) / from_date: (fetch data strictly AFTER
                  this date, for incremental updates; overrides the
                  compact window); see FetchWindow

Returns: SQA::DataFrame sorted ASCENDING (oldest to newest) for TA-Lib.




??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:122`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L122)

---

### `.ensure_daily!(ticker, rows, max_gap: = 5)`

Raises unless `rows` really are daily bars.

Yahoo answers a 1d request with coarser data rather than an error when it
decides the window is too wide, so granularity has to be checked rather
than trusted -- weekly bars stored as daily would silently corrupt every
indicator computed from them. The median gap is used because a genuine
daily series still contains long holiday breaks.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
    | `rows` | `Array<Hash>` | rows from {rows_from_chart} |
    | `max_gap` | `Integer` | largest plausible median gap, in days, between
consecutive daily bars: a three-day weekend plus stacked holidays |
!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:178`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L178)

---

### `.rows_from_chart(result)`

Convert one chart() result into an array of row Hashes ready for
SQA::DataFrame.new, using SQA's canonical column names directly.




??? info "Source Location"
    [`lib/sqa/data_frame/yahoo_finance.rb:201`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/yahoo_finance.rb#L201)

---

## 📝 Attributes

### 🔄 `cookie` <small>read/write</small>

Returns the value of attribute cookie.

### 🔄 `crumb` <small>read/write</small>

Returns the value of attribute crumb.

### 🔄 `auth_at` <small>read/write</small>

Returns the value of attribute auth_at.

### 🔄 `rate_limited_until` <small>read/write</small>

