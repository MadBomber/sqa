# 🔧 SQA::Lab::Stats

!!! note "Description"
    Annualized performance statistics from a per-bar return series.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/stats.rb:7`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L7)

## 🏭 Class Methods

### `.periods_per_year(dates)`

Bars per year derived from the actual date span, so the annualization
is right for daily, weekly or gappy data alike.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `dates` | `Array<Date>` |  |
!!! success "Returns"

    **Type:** `Float`

    

??? info "Source Location"
    [`lib/sqa/lab/stats.rb:17`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L17)

---

### `.summarize(returns, dates)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `returns` | `Array<Float>` | per-bar simple returns |
    | `dates` | `Array<Date>` | one date per return |
!!! success "Returns"

    **Type:** `Summary`

    

??? info "Source Location"
    [`lib/sqa/lab/stats.rb:28`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L28)

---

### `.sanitize(returns)`

Non-finite returns count as a flat bar.




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:40`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L40)

---

### `.mean(values)`




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L42)

---

### `.stddev(values)`

Sample standard deviation (n - 1).




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:45`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L45)

---

### `.sharpe(returns, periods_per_year)`

Annualized Sharpe ratio, risk-free rate 0. 0.0 when there is no variance.




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:54`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L54)

---

### `.sortino(returns, periods_per_year)`

Sortino with downside deviation taken as the RMS shortfall below 0 over
ALL bars -- not the standard deviation of the losing bars, which shrinks
with every flat bar and is 0 when every loss is the same size.




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:62`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L62)

---

### `.omega(returns)`

Sum of gains over sum of losses.




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:70`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L70)

---

### `.equity(returns)`

Compounded equity multiple after each bar (1.0 = starting capital).




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:77`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L77)

---

### `.max_drawdown(curve)`

Worst peak-to-trough decline as a negative fraction (-0.25 = down 25%).




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:83`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L83)

---

### `.annualize(ending_equity, bars, periods_per_year)`




??? info "Source Location"
    [`lib/sqa/lab/stats.rb:93`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/stats.rb#L93)

---

## 📝 Attributes

