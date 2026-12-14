# 📦 SQA::Lab::ScanSetup

!!! note "Description"
    The settings every scan cell is priced with: the signal, the per-side
    cost, the warm-up bars to skip and an optional cell filter.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/param_scan.rb:8`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L8)
    
    **Inherits from:** `Data`

## 🏭 Class Methods

### `.from(options)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `options` | `Hash` | signal:, fee: (required), warmup: (0), valid: (nil) |


??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:10`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L10)

---

## 🔨 Instance Methods

### `#signal()`

Returns the value of attribute signal


!!! success "Returns"

    **Type:** `Object`

    

    the current value of signal

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:8`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L8)

---

### `#fee()`

Returns the value of attribute fee


!!! success "Returns"

    **Type:** `Object`

    

    the current value of fee

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:8`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L8)

---

### `#warmup()`

Returns the value of attribute warmup


!!! success "Returns"

    **Type:** `Object`

    

    the current value of warmup

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:8`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L8)

---

### `#valid()`

Returns the value of attribute valid


!!! success "Returns"

    **Type:** `Object`

    

    the current value of valid

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:8`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L8)

---

### `#tests?(row, col)`

True when the (row, col) combination should be tested at all.


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L13)

---

### `#positions(bars, row, col)`

Positions of one combination on the full bars, trimmed of warm-up.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:16`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L16)

---

### `#backtest(bars, positions)`

Lab::Backtest of `positions` with this cost and warm-up.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:19`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L19)

---

## 📝 Attributes

### 👁️ `signal` <small>read-only</small>

Returns the value of attribute signal

### 👁️ `fee` <small>read-only</small>

Returns the value of attribute fee

### 👁️ `warmup` <small>read-only</small>

Returns the value of attribute warmup

### 👁️ `valid` <small>read-only</small>

Returns the value of attribute valid

