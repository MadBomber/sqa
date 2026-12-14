# 📦 SQA::Store::Portfolio::TradeRequest

!!! note "Description"
    The keywords {#record_trade} takes besides portfolio_id:, normalized:
    a lowercase ticker, a String action, Float shares and price.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:187`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L187)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#ticker()`

Returns the value of attribute ticker


!!! success "Returns"

    **Type:** `Object`

    

    the current value of ticker

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:187`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L187)

---

### `#action()`

Returns the value of attribute action


!!! success "Returns"

    **Type:** `Object`

    

    the current value of action

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:187`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L187)

---

### `#shares()`

Returns the value of attribute shares


!!! success "Returns"

    **Type:** `Object`

    

    the current value of shares

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:187`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L187)

---

### `#price()`

Returns the value of attribute price


!!! success "Returns"

    **Type:** `Object`

    

    the current value of price

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:187`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L187)

---

### `#commission()`

Returns the value of attribute commission


!!! success "Returns"

    **Type:** `Object`

    

    the current value of commission

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:187`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L187)

---

### `#traded_on()`

Returns the value of attribute traded_on


!!! success "Returns"

    **Type:** `Object`

    

    the current value of traded_on

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:187`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L187)

---

### `#note()`

Returns the value of attribute note


!!! success "Returns"

    **Type:** `Object`

    

    the current value of note

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:187`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L187)

---

### `#initialize(ticker:, action:, shares:, price:, commission: = nil, traded_on: = Date.today, note: = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `ticker` | `String` |  |
    | `action` | `String, Symbol` | One of {ACTIONS} |
    | `shares` | `Numeric` | Must be positive; fractional shares allowed |
    | `price` | `Numeric` | Must be positive |
    | `commission` | `Float, nil` | Defaults to the portfolio's commission |
    | `traded_on` | `Date, String` |  |
    | `note` | `String, nil` |  |
!!! success "Returns"

    **Type:** `TradeRequest`

    

    a new instance of TradeRequest

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:197`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L197)

---

### `#validate!()`


!!! success "Returns"

    **Type:** `TradeRequest`

    

    self

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:205`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L205)

---

### `#check_kind!(record)`

A watchlist only ever admits members (`open`); it never trades.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `record` | `Hash` | the portfolios row traded in |


??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:216`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L216)

---

### `#fee(default)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `default` | `Float, nil` | the portfolio's commission |
!!! success "Returns"

    **Type:** `Float`

    

    this trade's commission

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:225`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L225)

---

### `#total()`


!!! success "Returns"

    **Type:** `Float`

    

    shares * price

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:228`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L228)

---

### `#date()`


!!! success "Returns"

    **Type:** `String`

    

    traded_on as an ISO-8601 date

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:231`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L231)

---

### `#fill()`


!!! success "Returns"

    **Type:** `Fill`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:234`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L234)

---

### `#row_values(fee_amount)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fee_amount` | `Float` |  |
!!! success "Returns"

    **Type:** `Array`

    

    trades-table values from ticker through note

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:238`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L238)

---

## 📝 Attributes

### 👁️ `ticker` <small>read-only</small>

Returns the value of attribute ticker

### 👁️ `action` <small>read-only</small>

Returns the value of attribute action

### 👁️ `shares` <small>read-only</small>

Returns the value of attribute shares

### 👁️ `price` <small>read-only</small>

Returns the value of attribute price

### 👁️ `commission` <small>read-only</small>

Returns the value of attribute commission

### 👁️ `traded_on` <small>read-only</small>

Returns the value of attribute traded_on

### 👁️ `note` <small>read-only</small>

Returns the value of attribute note

