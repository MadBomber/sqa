# 📦 SQA::Lab::Paper::Ticket

!!! note "Description"
    One order as booked: positive quantity buys, negative sells.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/paper.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L107)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#symbol()`

Returns the value of attribute symbol


!!! success "Returns"

    **Type:** `Object`

    

    the current value of symbol

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L107)

---

### `#quantity()`

Returns the value of attribute quantity


!!! success "Returns"

    **Type:** `Object`

    

    the current value of quantity

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L107)

---

### `#price()`

Returns the value of attribute price


!!! success "Returns"

    **Type:** `Object`

    

    the current value of price

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L107)

---

### `#client_order_id()`

Returns the value of attribute client_order_id


!!! success "Returns"

    **Type:** `Object`

    

    the current value of client_order_id

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L107)

---

### `#buy?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:108`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L108)

---

### `#notional()`




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:109`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L109)

---

### `#bookable?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:110`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L110)

---

### `#refusal(cash, held, cost)`

Why a long-only cash account (no margin, no shorting) holding `cash`
and `held` shares must refuse this order, if it must.


!!! success "Returns"

    **Type:** `String, nil`

    

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:115`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L115)

---

### `#position_after(held, basis)`

The position row after this fill given what was held at what
average cost; nil when the position is closed out. A buy
re-averages the cost, a sell keeps it.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:126`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L126)

---

### `#realized(basis)`

Realized P&L of the part that was sold, against the average cost.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:134`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L134)

---

## 📝 Attributes

### 👁️ `symbol` <small>read-only</small>

Returns the value of attribute symbol

### 👁️ `quantity` <small>read-only</small>

Returns the value of attribute quantity

### 👁️ `price` <small>read-only</small>

Returns the value of attribute price

### 👁️ `client_order_id` <small>read-only</small>

Returns the value of attribute client_order_id

