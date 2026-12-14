# 🔧 SQA::Lab::Trades

!!! note "Description"
    Turns a priced position series into round-trip trades and trade statistics.
    
    A trade opens when the held weight leaves zero (or flips sign) and closes
    when it returns to zero (or flips). Resizing without a sign change stays
    inside the same trade. Each trade's `pnl` is its compounded contribution
    to the account, costs included.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/trades.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L12)

## 🏭 Class Methods

### `.extract(pnl, dates)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `pnl` | `Pnl::Result` |  |
    | `dates` | `Array<Date>` |  |
!!! success "Returns"

    **Type:** `Array<Trade>`

    

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:69`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L69)

---

### `.advance(open, step, date, trades)`

Close `open` when this bar leaves its side, open a trade when one
starts, and add the bar's leg. @return [OpenTrade, nil] the trade open after the bar




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:82`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L82)

---

### `.side_of(weight)`




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:92`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L92)

---

### `.summarize(trades, pnl, periods_per_year)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `trades` | `Array<Trade>` |  |
    | `pnl` | `Pnl::Result` |  |
    | `periods_per_year` | `Float` |  |
!!! success "Returns"

    **Type:** `Summary`

    

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L98)

---

### `.ratio(numerator, denominator)`




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:110`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L110)

---

### `.average(values)`




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:112`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L112)

---

### `.profit_factor(wins, losses)`




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:114`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L114)

---

## 📝 Attributes

