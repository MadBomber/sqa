# 🔧 SQA::Lab

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab.rb:30`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab.rb#L30)

## 🏭 Class Methods

### `.evaluate(bars, **options)`

Backtest, validate and gate one strategy in a single call.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `bars` | `Bars` |  |
    | `options` | `Hash` | the request:
signal: [#call] (bars, row_value, col_value) -> positions. Must be causal.
current: [Array(Numeric, Numeric)] the parameter pair being evaluated
rows: [Hash] row axis spec (see Axis.from)
cols: [Hash] column axis spec
fee: [Float, nil] per-side cost; nil = market default
warmup: [Integer, nil] bars to skip; nil = the longest integer window on the grid
valid: [#call, nil] (row, col) -> true when the combination makes sense
name: ('strategy'), symbol: (nil), mcpt_n: (Mcpt::DEFAULT_PERMUTATIONS), seed: (42) |
!!! success "Returns"

    **Type:** `Evaluation`

    

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:74`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L74)

---

### `.parameter_validation(bars, axes, setup)`

The parameter scan and the walk-forward over its grid. A step that
cannot run is skipped with a note rather than aborting the evaluation.


!!! success "Returns"

    **Type:** `Array(ParamScan::Result, WalkForward::Result, Array<String>)`

    

    either result may be nil

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:89`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L89)

---

### `.scan_grid(bars, axes, setup)`




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:95`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L95)

---

### `.walk_scan(bars, scan, setup)`




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:99`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L99)

---

### `.diagnostics(test)`

Execution sensitivity and regime split of the fixed-parameter backtest.




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:102`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L102)

---

### `.default_warmup(axes, specs)`

The longest bar-count parameter on the grid, so every cell is compared on
the same, fully warmed-up stretch of history.




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:109`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L109)

---

### `.permutation_test(test, count, seed)`




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:114`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L114)

---

### `.attempt(notes, label)`

Run a validation step; a Lab::Error becomes a note instead of aborting.




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L120)

---

## 📝 Attributes

