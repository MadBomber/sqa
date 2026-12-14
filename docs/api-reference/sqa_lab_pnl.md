# 🔧 SQA::Lab::Pnl

!!! note "Description"
    Prices a target-position series with no lookahead.
    
    `positions[t]` is the weight the strategy wants after seeing bar t's
    close (1.0 = fully long, 0.0 = flat, -1.0 = fully short, nil = keep the
    previous weight). It is filled at bar t+1's OPEN, so:
    
      overnight[t] = open[t] / close[t-1] - 1   earned by the weight held before the fill
      intraday[t]  = close[t] / open[t] - 1     earned by the weight held after the fill
      cost[t]      = |change in weight| * fee
    
    The series always starts flat, which is what lets a slice of history be
    priced on its own (parameter scans, walk-forward windows).

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/pnl.rb:18`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L18)

## 🏭 Class Methods

### `.price(bars, positions, fee:)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `bars` | `Bars` |  |
    | `positions` | `Array<Numeric, nil>` | target weight decided at each close |
    | `fee` | `Float` | per-side cost rate |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/pnl.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L33)

---

### `.holdings(positions)`


!!! success "Returns"

    **Type:** `Array(Array<Float>, Array<Float>)`

    

    the weight held during each
bar (after its fill) and the weight carried into it

??? info "Source Location"
    [`lib/sqa/lab/pnl.rb:47`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L47)

---

### `.weight_changes(held, prior)`




??? info "Source Location"
    [`lib/sqa/lab/pnl.rb:52`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L52)

---

### `.fill_forward(positions)`

nil keeps the previous weight; leading nils are flat.




??? info "Source Location"
    [`lib/sqa/lab/pnl.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L55)

---

### `.lag(values, bars)`

Shift right by `bars`, padding the front with 0.0 (flat).




??? info "Source Location"
    [`lib/sqa/lab/pnl.rb:64`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L64)

---

### `.price_legs(bars)`


!!! success "Returns"

    **Type:** `Array(Array<Float>, Array<Float>)`

    

    overnight and intraday returns per bar

??? info "Source Location"
    [`lib/sqa/lab/pnl.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L72)

---

### `.combine(held, prior, legs, costs)`




??? info "Source Location"
    [`lib/sqa/lab/pnl.rb:80`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L80)

---

### `.count_trades(delta_w)`

Number of bars on which the weight really changed.




??? info "Source Location"
    [`lib/sqa/lab/pnl.rb:88`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/pnl.rb#L88)

---

## 📝 Attributes

