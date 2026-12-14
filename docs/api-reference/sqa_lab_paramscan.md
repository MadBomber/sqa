# 🔧 SQA::Lab::ParamScan

!!! note "Description"
    Two-dimensional parameter scan that picks a PLATEAU, not a peak.
    
    The best single cell of a Sharpe grid is usually a fluke. The cell whose
    whole neighbourhood is good is the one likely to survive contact with new
    data, so cells are ranked by the mean Sharpe of their 3x3 neighbourhood.
    
    Canonical flow (see .run):
      nice_grid -> scan -> find_plateau -> (plateau on a border? extend that
      axis once and rescan) -> Result

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/param_scan.rb:31`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L31)

## 🏭 Class Methods

### `.nice_step(span, count, **options)`

Round span/(n-1) to the nearest {1, 2, 2.5, 5} x 10^k.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `options` | `Hash` | integer: (false) -- a whole-number step of at least 1 |


??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:130`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L130)

---

### `.step_for(span, count, scale)`

.nice_step on a given scale (RealScale or IntegerScale).




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:133`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L133)

---

### `.spreadable?(span, count)`

True when `count` cells can be spread over a positive, finite `span`.


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:143`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L143)

---

### `.nice_candidates(raw, scale)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:145`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L145)

---

### `.coarser(step, scale)`

Next nice step above `step` (used when an axis would exceed MAX_AXIS).




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:151`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L151)

---

### `.next_decade(step)`

The power of ten above `step`'s decade.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:157`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L157)

---

### `.nice_grid(low, high, current:, **options)`

One scan axis whose cells are `current + k * step`, so the strategy's
current value is ALWAYS a grid cell and its neighbours sit a clean
multiple of a meaningful step away.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `options` | `Hash` | count: (GRID_N), integer: (false), max_axis: (MAX_AXIS) |
!!! success "Returns"

    **Type:** `Array<Numeric>`

    

    ascending, containing `current`

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:164`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L164)

---

### `.step_range(low, high, current, step)`

Multiples k of `step` (relative to `current`) that cover [low, high].




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:175`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L175)

---

### `.lattice(current, step, range, scale)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:181`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L181)

---

### `.scan(bars, row_vals, col_vals, **setup)`

Sharpe of every (row, col) combination.

`signal` is called on the FULL bars so rolling windows are accurate;
`warmup` trims the P&L only. A combination that never trades is left
nil: a do-nothing Sharpe of 0.0 would beat every losing cell.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `setup` | `Hash` | signal: [#call] (bars, row_value, col_value) -> positions,
fee:, warmup: (0), valid: [#call, nil] (row_value, col_value) -> true to test the cell |
!!! success "Returns"

    **Type:** `Array<Array<Float, nil>>`

    

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:194`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L194)

---

### `.scan_row(bars, scored, row, col_vals, settings)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:200`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L200)

---

### `.cell_sharpe(scored, positions, fee)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:206`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L206)

---

### `.find_plateau(grid, window: = 1)`


!!! success "Returns"

    **Type:** `Array(Array(Integer, Integer), Array<Array<Float, nil>>)`

    

    the plateau cell and the grid of neighbourhood means

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:215`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L215)

---

### `.neighbourhood_row(grid, row, window)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:223`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L223)

---

### `.neighbourhood_mean(grid, row, col, window)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:228`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L228)

---

### `.cell_at(grid, row, col)`

A grid value, nil off the grid (negative indices do not wrap around).




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:235`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L235)

---

### `.best_cell(grid)`

Index of the largest non-nil value in a 2-D grid.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:238`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L238)

---

### `.indexed_values(values, row)`

[[value, [row, col]], ...] for the non-nil values of one grid row.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:244`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L244)

---

### `.on_edge(best_index, rows, cols)`

Which borders the plateau cell sits on: [[axis, :lo | :hi], ...].
A border plateau was measured on a truncated neighbourhood and the real
optimum may lie outside the scanned range.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:251`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L251)

---

### `.extend_axis(vals, side, count: = EDGE_EXTEND, floor: = nil, max_axis: = MAX_AXIS)`

Add up to `count` cells beyond one end (side :lo or :hi) of a uniform axis, at its own step.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:261`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L261)

---

### `.axis_extension(vals, edge, count)`

The `count` values beyond `edge`, nearest first.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:269`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L269)

---

### `.tidy(value)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:275`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L275)

---

### `.run(bars, row_vals, col_vals, floors: = [nil, nil], **setup)`

The whole flow, including the single edge extension.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `floors` | `Array(Numeric, Numeric)` | lowest allowed row / col value when extending |
    | `setup` | `Hash` | see .scan |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:281`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L281)

---

### `.extended_axes(outcome, floors)`

Row and column values with every border the plateau touched extended once.




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:289`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L289)

---

### `.plateau_pass(bars, rows, cols, setup)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:295`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L295)

---

### `.build(pass, extended:)`




??? info "Source Location"
    [`lib/sqa/lab/param_scan.rb:301`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/param_scan.rb#L301)

---

## 📝 Attributes

