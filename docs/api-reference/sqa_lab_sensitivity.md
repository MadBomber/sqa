# 🔧 SQA::Lab::Sensitivity

!!! note "Description"
    Execution-sensitivity grid: how fragile is the result to the two things a
    backtest always gets slightly wrong -- how fast you trade and what it costs?
    
    * delays: the same positions filled k bars late
    * fees: the same positions at the base cost plus an extra per-side cost
    * breakeven_fee: the per-side cost at which the gross profit is gone
    
    A strategy whose Sharpe collapses with a one-bar delay, or whose
    breakeven cost is close to its assumed cost, has no margin for reality.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/sensitivity.rb:15`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/sensitivity.rb#L15)

## 🏭 Class Methods

### `.run(bars, positions, fee:)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `bars` | `Bars` |  |
    | `positions` | `Array<Numeric, nil>` | target weights (already trimmed of warm-up) |
    | `fee` | `Float` | the per-side cost the backtest used |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/sensitivity.rb:37`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/sensitivity.rb#L37)

---

### `.delay_cells(bars, target, fee)`

{ delay in bars => Cell } for the same positions filled late.




??? info "Source Location"
    [`lib/sqa/lab/sensitivity.rb:48`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/sensitivity.rb#L48)

---

### `.fee_cells(bars, target, fee)`

{ extra per-side cost => Cell } for the same positions at a higher cost.




??? info "Source Location"
    [`lib/sqa/lab/sensitivity.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/sensitivity.rb#L51)

---

### `.turnover(bars, volume)`

Total absolute weight change (`volume`) per year of bars.




??? info "Source Location"
    [`lib/sqa/lab/sensitivity.rb:54`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/sensitivity.rb#L54)

---

### `.cell(bars, positions, fee)`




??? info "Source Location"
    [`lib/sqa/lab/sensitivity.rb:59`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/sensitivity.rb#L59)

---

## 📝 Attributes

