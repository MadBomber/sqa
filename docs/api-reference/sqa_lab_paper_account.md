# 📦 SQA::Lab::Paper::Account

!!! note "Description"
    A simulated brokerage account: cash plus average-cost positions,
    persisted atomically as JSON. Every order passes the Guard and is
    written to the Audit log whether it fills or not.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/paper.rb:140`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L140)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#directory()`

Returns the value of attribute directory.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:148`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L148)

---

### `#guard()`

Returns the value of attribute guard.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:148`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L148)

---

### `#audit()`

Returns the value of attribute audit.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:148`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L148)

---

### `#fee()`

Returns the value of attribute fee.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:148`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L148)

---

### `#initialize(directory, initial_cash: = DEFAULT_CASH, fee: = nil)`


!!! success "Returns"

    **Type:** `Account`

    

    a new instance of Account

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:150`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L150)

---

### `#ledger_path()`




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:158`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L158)

---

### `#cash()`




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:159`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L159)

---

### `#fills()`




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:160`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L160)

---

### `#positions()`


!!! success "Returns"

    **Type:** `Hash{String => Hash}`

    

    { symbol => { quantity:, cost: } } (cost = average price)

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:163`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L163)

---

### `#quantity(symbol)`




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:165`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L165)

---

### `#equity(prices = {})`

Cash plus positions marked at `prices` (a missing price uses the average cost).




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:168`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L168)

---

### `#order(symbol, quantity, price:, client_order_id: = nil)`

Buy (positive) or sell (negative) `quantity` at `price`.

A repeated `client_order_id` returns the earlier fill instead of
trading twice, so a retry after a crash is safe.


!!! success "Returns"

    **Type:** `Fill`

    

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:180`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L180)

---

### `#flatten(prices, reason: = 'flatten requested', source: = 'unknown')`

Sell everything at the given prices. Trips the guard first, so nothing
can re-enter behind the flatten; closing is the one action a halt allows.


!!! success "Returns"

    **Type:** `Array<Fill>`

    

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:197`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L197)

---

### `#plan(targets, prices)`

Orders needed to move the account to target weights -- without
sending them. Small differences are skipped: a rebalancer that chases
every tick of drift pays the spread forever.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `targets` | `Hash{String => Float}` | { symbol => fraction of equity } |
    | `prices` | `Hash{String => Float}` |  |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    [{ symbol:, quantity:, price:, value: }]

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:215`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L215)

---

### `#rebalance(targets, prices)`

plan + order, one fill per planned order.


!!! success "Returns"

    **Type:** `Array<Fill>`

    

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:228`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L228)

---

## 📝 Attributes

### 👁️ `directory` <small>read-only</small>

Returns the value of attribute directory.

### 👁️ `guard` <small>read-only</small>

Returns the value of attribute guard.

### 👁️ `audit` <small>read-only</small>

Returns the value of attribute audit.

### 👁️ `fee` <small>read-only</small>

Returns the value of attribute fee.

