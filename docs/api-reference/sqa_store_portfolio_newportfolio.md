# 📦 SQA::Store::Portfolio::NewPortfolio

!!! note "Description"
    The keywords {#create_portfolio} takes.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)
    
    **Inherits from:** `Data`

## 🏭 Class Methods

### `.copy_of(record, **overrides)`

A new portfolio modelled on an existing (or exported) one.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `record` | `Hash` | a portfolios row, or an export's portfolio section |
    | `overrides` | `Hash` | attributes to use instead of the record's |
!!! success "Returns"

    **Type:** `NewPortfolio`

    

    without a broker unless the kind is `real`

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:271`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L271)

---

## 🔨 Instance Methods

### `#name()`

Returns the value of attribute name


!!! success "Returns"

    **Type:** `Object`

    

    the current value of name

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)

---

### `#kind()`

Returns the value of attribute kind


!!! success "Returns"

    **Type:** `Object`

    

    the current value of kind

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)

---

### `#initial_cash()`

Returns the value of attribute initial_cash


!!! success "Returns"

    **Type:** `Object`

    

    the current value of initial_cash

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)

---

### `#commission()`

Returns the value of attribute commission


!!! success "Returns"

    **Type:** `Object`

    

    the current value of commission

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)

---

### `#description()`

Returns the value of attribute description


!!! success "Returns"

    **Type:** `Object`

    

    the current value of description

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)

---

### `#broker()`

Returns the value of attribute broker


!!! success "Returns"

    **Type:** `Object`

    

    the current value of broker

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)

---

### `#currency()`

Returns the value of attribute currency


!!! success "Returns"

    **Type:** `Object`

    

    the current value of currency

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)

---

### `#opened_on()`

Returns the value of attribute opened_on


!!! success "Returns"

    **Type:** `Object`

    

    the current value of opened_on

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:250`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L250)

---

### `#initialize(name:, kind:, initial_cash: = 0.0, commission: = 0.0, description: = nil, broker: = nil, currency: = 'USD', opened_on: = Date.today)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `name` | `String` | Unique, human-facing name |
    | `kind` | `String` | One of {KINDS} |
    | `initial_cash` | `Float` | Starting cash; meaningless for a watchlist |
    | `commission` | `Float` | Flat per-trade commission |
    | `description` | `String, nil` |  |
    | `broker` | `String, nil` | Only meaningful when kind is `real` |
    | `currency` | `String` |  |
    | `opened_on` | `Date, String` | Inception date |
!!! success "Returns"

    **Type:** `NewPortfolio`

    

    a new instance of NewPortfolio

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:261`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L261)

---

### `#without_foreign_broker()`


!!! success "Returns"

    **Type:** `NewPortfolio`

    

    self for a `real` portfolio, else a copy with no broker

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:279`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L279)

---

### `#watchlist?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:282`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L282)

---

### `#row_values(stamp)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stamp` | `String` | created_at / updated_at |
!!! success "Returns"

    **Type:** `Array`

    

    portfolios-table values; a watchlist holds no cash

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:286`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L286)

---

## 📝 Attributes

### 👁️ `name` <small>read-only</small>

Returns the value of attribute name

### 👁️ `kind` <small>read-only</small>

Returns the value of attribute kind

### 👁️ `initial_cash` <small>read-only</small>

Returns the value of attribute initial_cash

### 👁️ `commission` <small>read-only</small>

Returns the value of attribute commission

### 👁️ `description` <small>read-only</small>

Returns the value of attribute description

### 👁️ `broker` <small>read-only</small>

Returns the value of attribute broker

### 👁️ `currency` <small>read-only</small>

Returns the value of attribute currency

### 👁️ `opened_on` <small>read-only</small>

Returns the value of attribute opened_on

