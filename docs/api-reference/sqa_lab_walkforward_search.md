# 📦 SQA::Lab::WalkForward::Search

!!! note "Description"
    What every run of a walk-forward pass shares: the bars, the grid, the
    cached positions of every valid cell and the scan settings.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/walk_forward.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L61)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#bars()`

Returns the value of attribute bars


!!! success "Returns"

    **Type:** `Object`

    

    the current value of bars

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L61)

---

### `#row_vals()`

Returns the value of attribute row_vals


!!! success "Returns"

    **Type:** `Object`

    

    the current value of row_vals

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L61)

---

### `#col_vals()`

Returns the value of attribute col_vals


!!! success "Returns"

    **Type:** `Object`

    

    the current value of col_vals

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L61)

---

### `#cells()`

Returns the value of attribute cells


!!! success "Returns"

    **Type:** `Object`

    

    the current value of cells

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L61)

---

### `#positions()`

Returns the value of attribute positions


!!! success "Returns"

    **Type:** `Object`

    

    the current value of positions

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L61)

---

### `#setup()`

Returns the value of attribute setup


!!! success "Returns"

    **Type:** `Object`

    

    the current value of setup

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L61)

---

### `#pick(span)`

The plateau pick for one training window: { params:, train_sharpe: }.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:63`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L63)

---

### `#train_grid(train)`

Sharpe of every valid cell over the `train` bar range (nil elsewhere).




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:71`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L71)

---

### `#blank_grid()`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:78`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L78)

---

### `#cell_sharpe(slice, train, row, col)`

Sharpe of one cell over the `train` range, priced on its `slice` of bars.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L81)

---

### `#stitch(spans, picks)`

Each run's test window, taken from that run's own winner.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:84`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L84)

---

### `#price_out_of_sample(spans, picks)`

The stitched test windows priced once, as ONE out-of-sample series.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:89`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L89)

---

## 📝 Attributes

### 👁️ `bars` <small>read-only</small>

Returns the value of attribute bars

### 👁️ `row_vals` <small>read-only</small>

Returns the value of attribute row_vals

### 👁️ `col_vals` <small>read-only</small>

Returns the value of attribute col_vals

### 👁️ `cells` <small>read-only</small>

Returns the value of attribute cells

### 👁️ `positions` <small>read-only</small>

Returns the value of attribute positions

### 👁️ `setup` <small>read-only</small>

Returns the value of attribute setup

