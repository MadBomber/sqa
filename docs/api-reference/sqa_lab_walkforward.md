# 🔧 SQA::Lab::WalkForward

!!! note "Description"
    Rolling walk-forward validation: re-pick the parameters in every training
    window, apply them to the test window that follows, and stitch the test
    windows into ONE out-of-sample series.
    
    Three rules keep the result honest:
    
    1. Picking uses the neighbourhood mean (ParamScan.find_plateau), but the
       reported in-sample Sharpe is the picked cell's OWN Sharpe. A
       neighbourhood mean is structurally lower than its centre, so using it
       as the denominator would inflate the walk-forward efficiency.
    2. At a seam the new run's own position series takes over -- positions
       are cut, not reset to flat -- and the stitched series is priced once,
       so the cost of switching parameters is charged automatically and the
       per-run numbers add up to the stitched totals.
    3. Warm-up is skipped at the head of EVERY training window, so the runs
       are comparable. Test windows are not trimmed: they are already warm.
    
    Walk-forward efficiency (WFE) = out-of-sample Sharpe / mean in-sample
    Sharpe. Runs whose training Sharpe is <= 0 are excluded from the mean,
    and a mean below MIN_DENOMINATOR yields no WFE at all: dividing by a
    weak denominator would score a never-good strategy as "efficient".

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/walk_forward.rb:27`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L27)

## 🏭 Class Methods

### `.default_windows(total_days)`

Default (lookback_days, step_days) for a history of `total_days`.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:140`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L140)

---

### `.windows(bars, lookback_days, step_days, warmup)`

Bar-index windows [train_from, test_from, test_to] per run: training =
[train_from + warmup, test_from), test = [test_from, test_to). Test windows are contiguous, which is what lets them
be stitched.


!!! success "Returns"

    **Type:** `Array(Array<Array<Integer>>, Integer)`

    

    windows and unused tail days

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:152`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L152)

---

### `.run_window(bars, number, lookback_days, step_days, warmup)`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:162`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L162)

---

### `.run(bars, row_vals, col_vals, **options)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `options` | `Hash` | the scan settings (signal: [#call] (bars, row_value, col_value) -> positions,
fee:, warmup: (0), valid: (nil)) plus lookback_days: and step_days: (nil = defaults for the history) |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:177`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L177)

---

### `.search_for(bars, row_vals, col_vals, setup)`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:185`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L185)

---

### `.oos_range(spans)`

Bars covered by the stitched test windows.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:192`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L192)

---

### `.compound(returns)`

Compounded total of per-bar returns.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:195`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L195)

---

### `.position_cache(bars, signal)`

Signals are computed once per combination on the full history.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:198`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L198)

---

### `.assemble(search, spans, picks, schedule, tail)`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:202`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L202)

---

### `.in_sample_sharpe(picks)`


!!! success "Returns"

    **Type:** `Array(Float, Array<Integer>)`

    

    mean training Sharpe of the valid runs
(nil when none is valid) and the excluded run numbers

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:210`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L210)

---

### `.split_runs(train_sharpes)`


!!! success "Returns"

    **Type:** `Array(Array<Integer>, Array<Integer>)`

    

    valid run indices and excluded run numbers

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:217`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L217)

---

### `.efficiency(oos_sharpe, is_sharpe)`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:222`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L222)

---

## 📝 Attributes

