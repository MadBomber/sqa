# 🔧 SQA::Lab::Backtest

!!! note "Description"
    A weight-based backtest: target positions in, statistics and trades out.
    
    Unlike SQA::Backtest (share-based, fills on the signal bar's close) this
    engine fills at the next open, rebalances to the target fraction, and
    charges a per-side cost on every change in weight. See Pnl.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/backtest.rb:11`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/backtest.rb#L11)

## 🏭 Class Methods

### `.run(bars, positions, fee: = nil, warmup: = 0)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `bars` | `Bars` |  |
    | `positions` | `Array<Numeric, nil>` | target weight per bar, computed on ALL of `bars` |
    | `fee` | `Float, nil` | per-side cost; nil uses the market default |
    | `warmup` | `Integer` | leading bars excluded from the P&L (indicator warm-up) |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/backtest.rb:26`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/backtest.rb#L26)

---

### `.warnings_for(fee, pnl)`




??? info "Source Location"
    [`lib/sqa/lab/backtest.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/backtest.rb#L39)

---

## 📝 Attributes

