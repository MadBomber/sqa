# 📦 SQA::Store::Portfolio::Fill

!!! note "Description"
    The part of a trade that the position arithmetic depends on.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L117)
    
    **Inherits from:** `Data`

## 🏭 Class Methods

### `.from_row(row)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `Hash` | A `trades` row |
!!! success "Returns"

    **Type:** `Fill`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:122`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L122)

---

## 🔨 Instance Methods

### `#ticker()`

Returns the value of attribute ticker


!!! success "Returns"

    **Type:** `Object`

    

    the current value of ticker

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L117)

---

### `#action()`

Returns the value of attribute action


!!! success "Returns"

    **Type:** `Object`

    

    the current value of action

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L117)

---

### `#shares()`

Returns the value of attribute shares


!!! success "Returns"

    **Type:** `Object`

    

    the current value of shares

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L117)

---

### `#price()`

Returns the value of attribute price


!!! success "Returns"

    **Type:** `Object`

    

    the current value of price

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L117)

---

### `#total()`

Returns the value of attribute total


!!! success "Returns"

    **Type:** `Object`

    

    the current value of total

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L117)

---

### `#date()`

Returns the value of attribute date


!!! success "Returns"

    **Type:** `Object`

    

    the current value of date

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L117)

---

### `#sale?()`


!!! success "Returns"

    **Type:** `Boolean`

    

    true when the fill reduces a holding

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:128`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L128)

---

### `#increase(held)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `held` | `Holding, nil` | Existing holding, if any |
!!! success "Returns"

    **Type:** `Holding`

    

    held with this buy/open averaged in, or a new holding

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:132`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L132)

---

### `#reduce(held)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `held` | `Holding, nil` |  |
!!! success "Returns"

    **Type:** `Holding, nil`

    

    nil when this sale closes the position entirely

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:141`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L141)

---

### `#cash_delta(fee)`

`open` establishes a basis without a cash movement — it represents
shares already held, not shares bought.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fee` | `Float` | the trade's commission |
!!! success "Returns"

    **Type:** `Float`

    

    the change to the portfolio's cash

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:152`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L152)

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

### 👁️ `total` <small>read-only</small>

Returns the value of attribute total

### 👁️ `date` <small>read-only</small>

Returns the value of attribute date

