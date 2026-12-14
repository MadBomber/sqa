# 🔧 SQA::Lab::Costs

!!! note "Description"
    Default per-side trading cost. A backtest that trades for free is the
    most common way to manufacture an edge, so the Lab never defaults to 0.
    
    Each rate is ONE side (the engine charges |change in weight| x fee on
    every position change) and is meant to cover commission, spread and
    slippage together: a conservative default, not a broker quote.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/costs.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/costs.rb#L12)

## 🏭 Class Methods

### `.resolve(fee = nil, market: = :us_stock)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fee` | `Float, nil` | an explicit per-side rate, or nil for the default |
    | `market` | `Symbol` | key into DEFAULT_FEES |
!!! success "Returns"

    **Type:** `Float`

    

    the per-side rate to backtest with

??? info "Source Location"
    [`lib/sqa/lab/costs.rb:26`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/costs.rb#L26)

---

### `.warning(fee)`


!!! success "Returns"

    **Type:** `String, nil`

    

    a warning when the cost assumption is unrealistic

??? info "Source Location"
    [`lib/sqa/lab/costs.rb:34`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/costs.rb#L34)

---

## 📝 Attributes

