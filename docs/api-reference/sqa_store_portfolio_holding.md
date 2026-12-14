# 📦 SQA::Store::Portfolio::Holding

!!! note "Description"
    A position as it is written — the shape the cost-basis arithmetic
    produces and the `positions` table stores.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:75`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L75)
    
    **Inherits from:** `Data`

## 🏭 Class Methods

### `.from_row(row)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `Hash, nil` | A `positions` row |
!!! success "Returns"

    **Type:** `Holding, nil`

    

    nil when nothing is held

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:80`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L80)

---

## 🔨 Instance Methods

### `#ticker()`

Returns the value of attribute ticker


!!! success "Returns"

    **Type:** `Object`

    

    the current value of ticker

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:75`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L75)

---

### `#shares()`

Returns the value of attribute shares


!!! success "Returns"

    **Type:** `Object`

    

    the current value of shares

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:75`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L75)

---

### `#avg_cost()`

Returns the value of attribute avg_cost


!!! success "Returns"

    **Type:** `Object`

    

    the current value of avg_cost

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:75`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L75)

---

### `#total_cost()`

Returns the value of attribute total_cost


!!! success "Returns"

    **Type:** `Object`

    

    the current value of total_cost

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:75`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L75)

---

### `#opened_on()`

Returns the value of attribute opened_on


!!! success "Returns"

    **Type:** `Object`

    

    the current value of opened_on

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:75`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L75)

---

### `#values()`


!!! success "Returns"

    **Type:** `Array`

    

    the positions-table column values, in column order

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:88`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L88)

---

### `#add(fill)`

Averages a purchase into the holding.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fill` | `Fill` | a buy or an open |
!!! success "Returns"

    **Type:** `Holding`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:94`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L94)

---

### `#reduce_by(sold)`

Average cost per share is unchanged by a partial sale; only the
remaining basis shrinks, proportionally.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `sold` | `Float` | shares sold |
!!! success "Returns"

    **Type:** `Holding, nil`

    

    nil when the sale closes the position entirely

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L107)

---

## 📝 Attributes

### 👁️ `ticker` <small>read-only</small>

Returns the value of attribute ticker

### 👁️ `shares` <small>read-only</small>

Returns the value of attribute shares

### 👁️ `avg_cost` <small>read-only</small>

Returns the value of attribute avg_cost

### 👁️ `total_cost` <small>read-only</small>

Returns the value of attribute total_cost

### 👁️ `opened_on` <small>read-only</small>

Returns the value of attribute opened_on

