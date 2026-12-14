# 📦 SQA::Lab::ParamScan::Result

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#row_vals()`

Returns the value of attribute row_vals


!!! success "Returns"

    **Type:** `Object`

    

    the current value of row_vals

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#col_vals()`

Returns the value of attribute col_vals


!!! success "Returns"

    **Type:** `Object`

    

    the current value of col_vals

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#grid()`

Returns the value of attribute grid


!!! success "Returns"

    **Type:** `Object`

    

    the current value of grid

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#neighbourhood()`

Returns the value of attribute neighbourhood


!!! success "Returns"

    **Type:** `Object`

    

    the current value of neighbourhood

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#best_index()`

Returns the value of attribute best_index


!!! success "Returns"

    **Type:** `Object`

    

    the current value of best_index

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#best_row()`

Returns the value of attribute best_row


!!! success "Returns"

    **Type:** `Object`

    

    the current value of best_row

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#best_col()`

Returns the value of attribute best_col


!!! success "Returns"

    **Type:** `Object`

    

    the current value of best_col

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#plateau_sharpe()`

Returns the value of attribute plateau_sharpe


!!! success "Returns"

    **Type:** `Object`

    

    the current value of plateau_sharpe

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#cell_sharpe()`

Returns the value of attribute cell_sharpe


!!! success "Returns"

    **Type:** `Object`

    

    the current value of cell_sharpe

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#peak_index()`

Returns the value of attribute peak_index


!!! success "Returns"

    **Type:** `Object`

    

    the current value of peak_index

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#peak_sharpe()`

Returns the value of attribute peak_sharpe


!!! success "Returns"

    **Type:** `Object`

    

    the current value of peak_sharpe

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#edges()`

Returns the value of attribute edges


!!! success "Returns"

    **Type:** `Object`

    

    the current value of edges

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#extended()`

Returns the value of attribute extended


!!! success "Returns"

    **Type:** `Object`

    

    the current value of extended

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L36)

---

### `#locate(row, col)`

Location of a parameter pair on the grid, or nil when it is off the lattice.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L39)

---

### `#sharpe_at(row, col)`

Sharpe of an arbitrary cell (nil when invalid or never traded).




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:46`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L46)

---

### `#peak_robustness()`

How much of the single best cell's Sharpe survives in its neighbourhood.
Near 1.0 = a broad plateau; near 0 = an isolated spike.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:53`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L53)

---

### `#on_edge?()`

True when the plateau is still on a border after the one extension.


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L60)

---

### `#cells_tested()`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:62`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L62)

---

## 📝 Attributes

### 👁️ `row_vals` <small>read-only</small>

Returns the value of attribute row_vals

### 👁️ `col_vals` <small>read-only</small>

Returns the value of attribute col_vals

### 👁️ `grid` <small>read-only</small>

Returns the value of attribute grid

### 👁️ `neighbourhood` <small>read-only</small>

Returns the value of attribute neighbourhood

### 👁️ `best_index` <small>read-only</small>

Returns the value of attribute best_index

### 👁️ `best_row` <small>read-only</small>

Returns the value of attribute best_row

### 👁️ `best_col` <small>read-only</small>

Returns the value of attribute best_col

### 👁️ `plateau_sharpe` <small>read-only</small>

Returns the value of attribute plateau_sharpe

### 👁️ `cell_sharpe` <small>read-only</small>

Returns the value of attribute cell_sharpe

### 👁️ `peak_index` <small>read-only</small>

Returns the value of attribute peak_index

### 👁️ `peak_sharpe` <small>read-only</small>

Returns the value of attribute peak_sharpe

### 👁️ `edges` <small>read-only</small>

Returns the value of attribute edges

### 👁️ `extended` <small>read-only</small>

Returns the value of attribute extended

