# 📦 SQA::Lab::Bars

!!! note "Description"
    Daily OHLCV bars, oldest first, as plain parallel arrays.
    
    Opens, highs and lows are put on the same (dividend/split adjusted) basis
    as the closes: the overnight return (previous close -> open) is only
    meaningful when both prices share a basis.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/bars.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L13)
    
    **Inherits from:** `Data`

## 🏭 Class Methods

### `.from_stock(stock)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stock` | `SQA::Stock` |  |
!!! success "Returns"

    **Type:** `Bars`

    

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:16`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L16)

---

### `.from_frame(frame)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `frame` | `SQA::DataFrame, SQA::DataFrame::Table` | SQA price columns |
!!! success "Returns"

    **Type:** `Bars`

    

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:20`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L20)

---

### `.build(dates:, closes:, **columns)`

Build bars from arrays. Anything but dates and closes is optional;
a missing open/high/low falls back to the close.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `columns` | `Hash` | opens:, highs:, lows:, volumes: (each optional) |
!!! success "Returns"

    **Type:** `Bars`

    

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:37`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L37)

---

### `.optional_columns(closes, given)`

Opens, highs, lows and volumes as Floats; a missing (or nil) column
falls back to the closes (zero for volumes).




??? info "Source Location"
    [`lib/sqa/lab/bars.rb:44`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L44)

---

### `.to_date(value)`




??? info "Source Location"
    [`lib/sqa/lab/bars.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L49)

---

### `.rebase(values, raw_closes, adjusted_closes)`

Scale `values` from the raw-close basis onto the adjusted-close basis.




??? info "Source Location"
    [`lib/sqa/lab/bars.rb:52`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L52)

---

## 🔨 Instance Methods

### `#dates()`

Returns the value of attribute dates


!!! success "Returns"

    **Type:** `Object`

    

    the current value of dates

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L13)

---

### `#opens()`

Returns the value of attribute opens


!!! success "Returns"

    **Type:** `Object`

    

    the current value of opens

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L13)

---

### `#highs()`

Returns the value of attribute highs


!!! success "Returns"

    **Type:** `Object`

    

    the current value of highs

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L13)

---

### `#lows()`

Returns the value of attribute lows


!!! success "Returns"

    **Type:** `Object`

    

    the current value of lows

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L13)

---

### `#closes()`

Returns the value of attribute closes


!!! success "Returns"

    **Type:** `Object`

    

    the current value of closes

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L13)

---

### `#volumes()`

Returns the value of attribute volumes


!!! success "Returns"

    **Type:** `Object`

    

    the current value of volumes

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L13)

---

### `#size()`




??? info "Source Location"
    [`lib/sqa/lab/bars.rb:62`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L62)

---

### `#slice(range)`


!!! success "Returns"

    **Type:** `Bars`

    

    the bars in `range` (bar indices)

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:65`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L65)

---

### `#span_days()`

Calendar days between the first and last bar.




??? info "Source Location"
    [`lib/sqa/lab/bars.rb:71`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L71)

---

### `#index_on_or_after(date)`

Index of the first bar dated on or after `date` (size when none).




??? info "Source Location"
    [`lib/sqa/lab/bars.rb:74`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L74)

---

### `#validate!()`


!!! success "Returns"

    **Type:** `self`

    

??? info "Source Location"
    [`lib/sqa/lab/bars.rb:78`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/bars.rb#L78)

---

## 📝 Attributes

### 👁️ `dates` <small>read-only</small>

Returns the value of attribute dates

### 👁️ `opens` <small>read-only</small>

Returns the value of attribute opens

### 👁️ `highs` <small>read-only</small>

Returns the value of attribute highs

### 👁️ `lows` <small>read-only</small>

Returns the value of attribute lows

### 👁️ `closes` <small>read-only</small>

Returns the value of attribute closes

### 👁️ `volumes` <small>read-only</small>

Returns the value of attribute volumes

