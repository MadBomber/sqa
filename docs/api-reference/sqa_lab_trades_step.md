# 📦 SQA::Lab::Trades::Step

!!! note "Description"
    One bar of a priced position series: the weight held after its fill
    (`now`) and the weight carried into it (`before`).

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/trades.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L22)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#pnl()`

Returns the value of attribute pnl


!!! success "Returns"

    **Type:** `Object`

    

    the current value of pnl

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L22)

---

### `#index()`

Returns the value of attribute index


!!! success "Returns"

    **Type:** `Object`

    

    the current value of index

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L22)

---

### `#now()`

Returns the value of attribute now


!!! success "Returns"

    **Type:** `Object`

    

    the current value of now

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L22)

---

### `#before()`

Returns the value of attribute before


!!! success "Returns"

    **Type:** `Object`

    

    the current value of before

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L22)

---

### `#side()`




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:23`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L23)

---

### `#holding?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:24`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L24)

---

### `#entry_leg()`

Contribution of the bar on which a trade is entered at the open.




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:27`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L27)

---

### `#holding_leg()`

Contribution of a later bar to a trade still open after its fill.




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:30`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L30)

---

### `#exit_leg()`

Contribution of the bar on which a trade is exited at the open.




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L33)

---

### `#overnight()`




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:35`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L35)

---

### `#intraday()`




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L36)

---

### `#fee_rate()`

The per-side fee rate implied by this bar's cost.




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L39)

---

### `#resize_cost()`

A same-sign resize is paid for by the trade it belongs to.




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:45`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L45)

---

## 📝 Attributes

### 👁️ `pnl` <small>read-only</small>

Returns the value of attribute pnl

### 👁️ `index` <small>read-only</small>

Returns the value of attribute index

### 👁️ `now` <small>read-only</small>

Returns the value of attribute now

### 👁️ `before` <small>read-only</small>

Returns the value of attribute before

