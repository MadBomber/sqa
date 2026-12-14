# 📦 SQA::Portfolio::Position

!!! note "Description"
    Represents a single position in the portfolio

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)
    
    **Inherits from:** `Struct`

## 🔨 Instance Methods

### `#ticker=(value)`

Sets the attribute ticker

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Object` | the value to set the attribute ticker to. |
!!! success "Returns"

    **Type:** `Object`

    

    the newly set value

??? info "Source Location"
    [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)

---

### `#ticker()`

Returns the value of attribute ticker


!!! success "Returns"

    **Type:** `Object`

    

    the current value of ticker

??? info "Source Location"
    [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)

---

### `#shares=(value)`

Sets the attribute shares

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Object` | the value to set the attribute shares to. |
!!! success "Returns"

    **Type:** `Object`

    

    the newly set value

??? info "Source Location"
    [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)

---

### `#shares()`

Returns the value of attribute shares


!!! success "Returns"

    **Type:** `Object`

    

    the current value of shares

??? info "Source Location"
    [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)

---

### `#avg_cost=(value)`

Sets the attribute avg_cost

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Object` | the value to set the attribute avg_cost to. |
!!! success "Returns"

    **Type:** `Object`

    

    the newly set value

??? info "Source Location"
    [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)

---

### `#avg_cost()`

Returns the value of attribute avg_cost


!!! success "Returns"

    **Type:** `Object`

    

    the current value of avg_cost

??? info "Source Location"
    [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)

---

### `#total_cost=(value)`

Sets the attribute total_cost

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Object` | the value to set the attribute total_cost to. |
!!! success "Returns"

    **Type:** `Object`

    

    the newly set value

??? info "Source Location"
    [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)

---

### `#total_cost()`

Returns the value of attribute total_cost


!!! success "Returns"

    **Type:** `Object`

    

    the current value of total_cost

??? info "Source Location"
    [`lib/sqa/portfolio.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L11)

---

### `#value(current_price)`




??? info "Source Location"
    [`lib/sqa/portfolio.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L12)

---

### `#profit_loss(current_price)`




??? info "Source Location"
    [`lib/sqa/portfolio.rb:16`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L16)

---

### `#profit_loss_percent(current_price)`




??? info "Source Location"
    [`lib/sqa/portfolio.rb:20`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L20)

---

### `#add(added_shares, cost)`

Add +added_shares+ bought for +cost+ in total, re-averaging the cost.




??? info "Source Location"
    [`lib/sqa/portfolio.rb:26`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L26)

---

### `#remove(sold_shares)`

Remove +sold_shares+, reducing the total cost proportionally;
avg_cost stays the same.




??? info "Source Location"
    [`lib/sqa/portfolio.rb:34`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio.rb#L34)

---

## 📝 Attributes

### 🔄 `ticker` <small>read/write</small>

Returns the value of attribute ticker

### 🔄 `shares` <small>read/write</small>

Returns the value of attribute shares

### 🔄 `avg_cost` <small>read/write</small>

Returns the value of attribute avg_cost

### 🔄 `total_cost` <small>read/write</small>

Returns the value of attribute total_cost

