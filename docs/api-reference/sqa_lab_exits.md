# 🔧 SQA::Lab::Exits

!!! note "Description"
    Applies protective exits to a base position series.
    
    Hand-written exit loops are where backtests quietly cheat (selling at the
    stop price a gap jumped straight over, or re-entering on the very bar
    that stopped out). The rules here are fixed:
    
    * a trade's reference price is its FILL: the open after the signal bar
    * an exit is DECIDED on a bar's close and FILLED at the next open --
      never at the stop level itself
    * after an exit the position stays flat until the base signal changes
      side (or `cooldown_bars` flat bars have passed)

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/exits.rb:17`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L17)

## 🏭 Class Methods

### `.apply(positions, bars, **options)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `positions` | `Array<Numeric, nil>` | base target weights |
    | `bars` | `Bars` |  |
    | `options` | `Hash` | the exit rules, each optional (give at least one of the first four):
stop_pct: [Float, nil] exit once the trade is down this fraction from its fill
take_profit_pct: [Float, nil] exit once it is up this fraction
trail_pct: [Float, nil] exit once it gives back this fraction from its best price
max_bars: [Integer, nil] exit after holding this many bars
trigger: [:close, :intrabar] test levels against the close (default), or the bar's high/low
cooldown_bars: [Integer, nil] re-enter after this many flat bars if the base still wants in |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/exits.rb:66`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L66)

---

### `.walk(base, bars, rules)`




??? info "Source Location"
    [`lib/sqa/lab/exits.rb:73`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L73)

---

### `.step(state, want, bars, index, rules)`

Advance the pass by one bar: update the live trade, maybe exit it, and
record the position actually held.




??? info "Source Location"
    [`lib/sqa/lab/exits.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L81)

---

### `.side_of(weight)`




??? info "Source Location"
    [`lib/sqa/lab/exits.rb:90`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L90)

---

### `.live_trade(trade, previous, open)`

The trade that is live during this bar, given the weight decided on the
previous close (filled at this bar's open).




??? info "Source Location"
    [`lib/sqa/lab/exits.rb:94`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L94)

---

### `.release_block(state, want, rules)`

Lift the post-exit block when the base signal changed side or the cooldown ran out.




??? info "Source Location"
    [`lib/sqa/lab/exits.rb:102`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L102)

---

### `.record_exit(state, bars, index, reason)`




??? info "Source Location"
    [`lib/sqa/lab/exits.rb:112`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L112)

---

### `.exit_reason(trade, bars, index, rules)`


!!! success "Returns"

    **Type:** `Symbol, nil`

    

    why the trade exits on this bar, if it does

??? info "Source Location"
    [`lib/sqa/lab/exits.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L120)

---

### `.level_reason(trade, adverse, favorable, rules)`




??? info "Source Location"
    [`lib/sqa/lab/exits.rb:128`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L128)

---

### `.move(side, price, reference)`

Signed fractional move from `reference` to `price`, positive when the trade gains.




??? info "Source Location"
    [`lib/sqa/lab/exits.rb:138`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/exits.rb#L138)

---

## 📝 Attributes

