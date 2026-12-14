# 📦 SQA::Lab::WalkForward::Stitched

!!! note "Description"
    The priced out-of-sample series and where it starts on the full bars.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/walk_forward.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L98)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#dates()`

Returns the value of attribute dates


!!! success "Returns"

    **Type:** `Object`

    

    the current value of dates

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L98)

---

### `#oos_dates()`

Returns the value of attribute oos_dates


!!! success "Returns"

    **Type:** `Object`

    

    the current value of oos_dates

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L98)

---

### `#pnl()`

Returns the value of attribute pnl


!!! success "Returns"

    **Type:** `Object`

    

    the current value of pnl

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L98)

---

### `#offset()`

Returns the value of attribute offset


!!! success "Returns"

    **Type:** `Object`

    

    the current value of offset

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L98)

---

### `#returns()`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:99`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L99)

---

### `#stats()`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:100`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L100)

---

### `#result(spans, picks, **fields)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fields` | `Hash` | is_sharpe:, excluded_runs:, lookback_days:, step_days:, tail_days: |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:104`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L104)

---

### `#runs(spans, picks)`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:111`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L111)

---

### `#run_for(span, pick, number)`

Per-run test numbers are cut out of the ONE stitched series, never re-priced.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:114`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L114)

---

### `#window_dates(train_from, test_from, test_to)`




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L120)

---

### `#segment(test_from, test_to)`

Positions of bars [test_from, test_to) within the stitched series.




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:126`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L126)

---

### `#test_numbers(test_from, test_to)`

Sharpe, return and trades of the test window [test_from, test_to).




??? info "Source Location"
    [`lib/sqa/lab/walk_forward.rb:129`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/walk_forward.rb#L129)

---

## 📝 Attributes

### 👁️ `dates` <small>read-only</small>

Returns the value of attribute dates

### 👁️ `oos_dates` <small>read-only</small>

Returns the value of attribute oos_dates

### 👁️ `pnl` <small>read-only</small>

Returns the value of attribute pnl

### 👁️ `offset` <small>read-only</small>

Returns the value of attribute offset

