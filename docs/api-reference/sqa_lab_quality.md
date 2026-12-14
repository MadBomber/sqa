# 🔧 SQA::Lab::Quality

!!! note "Description"
    Quality gates: turns an evaluation's raw numbers into checks and a verdict.
    
      :fail    -- the result cannot be trusted at all (look-ahead, no trades)
      :caution -- it ran, but at least one sign of overfitting or fragility
      :pass    -- nothing here argues against it (which is not a promise)
    
    The thresholds are judgment calls, kept in one place so they can be
    argued with. A gate reports; the decision stays with the human.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/quality.rb:14`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L14)

## 🏭 Class Methods

### `.checks(evaluation)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `evaluation` | `Evaluation` |  |
!!! success "Returns"

    **Type:** `Array<Check>`

    

??? info "Source Location"
    [`lib/sqa/lab/quality.rb:29`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L29)

---

### `.scan_checks(evaluation)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:34`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L34)

---

### `.backtest_checks(backtest)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L36)

---

### `.sensitivity_checks(sensitivity)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:38`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L38)

---

### `.verdict(checks)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `checks` | `Array<Check>` |  |
!!! success "Returns"

    **Type:** `Symbol`

    

    :fail, :caution or :pass

??? info "Source Location"
    [`lib/sqa/lab/quality.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L42)

---

### `.check(id, level, message)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L49)

---

### `.lookahead(result)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L51)

---

### `.costs(backtest)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:59`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L59)

---

### `.trades(backtest)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:66`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L66)

---

### `.benchmark(backtest)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:74`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L74)

---

### `.mcpt(result)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:84`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L84)

---

### `.plateau(scan, current)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:93`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L93)

---

### `.edge_check(scan)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:99`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L99)

---

### `.robustness_check(scan)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:105`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L105)

---

### `.current_check(scan, current)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L117)

---

### `.walk_forward(result)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:124`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L124)

---

### `.delay(sensitivity)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:138`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L138)

---

### `.fee_headroom(sensitivity)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:146`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L146)

---

### `.num(value, digits = 2)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:154`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L154)

---

### `.pct(value, digits = 1)`




??? info "Source Location"
    [`lib/sqa/lab/quality.rb:156`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/quality.rb#L156)

---

## 📝 Attributes

