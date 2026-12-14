# 📦 SQA::Backtest::Parts::Tape

!!! note "Description"
    The price series one run walks over, oldest first.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/backtest.rb:90`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L90)
    
    **Inherits from:** `Data`

## 🏭 Class Methods

### `.from(stock)`




??? info "Source Location"
    [`lib/sqa/backtest.rb:91`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L91)

---

## 🔨 Instance Methods

### `#timestamps()`

Returns the value of attribute timestamps


!!! success "Returns"

    **Type:** `Object`

    

    the current value of timestamps

??? info "Source Location"
    [`lib/sqa/backtest.rb:90`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L90)

---

### `#prices()`

Returns the value of attribute prices


!!! success "Returns"

    **Type:** `Object`

    

    the current value of prices

??? info "Source Location"
    [`lib/sqa/backtest.rb:90`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L90)

---

### `#ticker()`

Returns the value of attribute ticker


!!! success "Returns"

    **Type:** `Object`

    

    the current value of ticker

??? info "Source Location"
    [`lib/sqa/backtest.rb:90`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L90)

---

### `#index_range(start_date, end_date)`

Bar indices whose dates fall inside [start_date, end_date].




??? info "Source Location"
    [`lib/sqa/backtest.rb:97`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L97)

---

### `#quote(index)`




??? info "Source Location"
    [`lib/sqa/backtest.rb:103`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L103)

---

### `#history(index)`

Prices up to and including bar `index`.




??? info "Source Location"
    [`lib/sqa/backtest.rb:106`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L106)

---

## 📝 Attributes

### 👁️ `timestamps` <small>read-only</small>

Returns the value of attribute timestamps

### 👁️ `prices` <small>read-only</small>

Returns the value of attribute prices

### 👁️ `ticker` <small>read-only</small>

Returns the value of attribute ticker

