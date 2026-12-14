# 📦 SQA::Backtest::Parts::Sizing

!!! note "Description"
    How much cash each buy commits: all of it (:all_cash) or a fraction,
    net of the per-trade commission.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/backtest.rb:111`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L111)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#commission()`

Returns the value of attribute commission


!!! success "Returns"

    **Type:** `Object`

    

    the current value of commission

??? info "Source Location"
    [`lib/sqa/backtest.rb:111`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L111)

---

### `#position_size()`

Returns the value of attribute position_size


!!! success "Returns"

    **Type:** `Object`

    

    the current value of position_size

??? info "Source Location"
    [`lib/sqa/backtest.rb:111`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L111)

---

### `#shares(cash, price)`

Whole shares a buy at `price` would take out of `cash`.




??? info "Source Location"
    [`lib/sqa/backtest.rb:113`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L113)

---

### `#affordable?(cash, price)`

True when at least one share, plus commission, fits in `cash`.


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/backtest.rb:119`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L119)

---

## 📝 Attributes

### 👁️ `commission` <small>read-only</small>

Returns the value of attribute commission

### 👁️ `position_size` <small>read-only</small>

Returns the value of attribute position_size

