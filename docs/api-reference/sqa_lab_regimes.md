# 🔧 SQA::Lab::Regimes

!!! note "Description"
    Splits a strategy's returns by market condition, to show WHERE the
    performance came from: one good year, bull markets only, calm markets only.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/regimes.rb:8`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L8)

## 🏭 Class Methods

### `.analyze(returns, bars, trend_window: = TREND_WINDOW, vol_window: = VOL_WINDOW)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `returns` | `Array<Float>` | strategy return per bar |
    | `bars` | `Bars` | the bars those returns were earned on |
    | `trend_window` | `Integer` | moving-average bars for the trend split |
    | `vol_window` | `Integer` | bars of the rolling volatility for the high/low volatility split |
!!! success "Returns"

    **Type:** `Array<Bucket>`

    

    buckets with fewer than 2 bars are omitted

??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:21`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L21)

---

### `.year_masks(dates)`




??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:28`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L28)

---

### `.year_mask(dates, year)`




??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L32)

---

### `.trend_masks(closes, window)`




??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:34`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L34)

---

### `.volatility_masks(closes, window)`




??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:40`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L40)

---

### `.log_changes(closes)`

Log return of each close over the one before it (0.0 for the first bar).




??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:48`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L48)

---

### `.rolling(values, window)`

Trailing-window statistic; nil until the window is full.




??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:53`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L53)

---

### `.bucket(group, label, returns, mask, periods_per_year)`




??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:57`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L57)

---

### `.bucket_stats(picked, periods_per_year)`

Annualized return, volatility and Sharpe, and max drawdown of `picked` returns.




??? info "Source Location"
    [`lib/sqa/lab/regimes.rb:67`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/regimes.rb#L67)

---

## 📝 Attributes

