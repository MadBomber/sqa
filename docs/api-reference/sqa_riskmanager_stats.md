# 🔧 SQA::RiskManager::Stats

!!! note "Description"
    Pure statistics behind the risk metrics.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/risk_manager.rb:43`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L43)

## 🏭 Class Methods

### `.mean(values)`

Arithmetic mean of a non-empty +values+ array.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:48`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L48)

---

### `.variance(values)`

Population variance of a non-empty +values+ array.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:54`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L54)

---

### `.standard_deviation(values)`

Calculate standard deviation




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L61)

---

### `.sum_of_squares(values)`

Sum of the squares of +values+.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:69`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L69)

---

### `.annualized_ratio(mean_excess, deviation, periods_per_year)`

Mean excess return per unit of deviation, annualized; 0.0 when the
deviation is zero.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:76`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L76)

---

### `.downside_deviation(excess_returns)`

Downside deviation: squared shortfalls averaged over all periods, or
nil when no period fell short.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:85`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L85)

---

### `.kelly_fraction(win_rate, win_loss_ratio)`

Kelly formula: f = (p * b - q) / b for win rate p and win/loss ratio b.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:94`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L94)

---

### `.annualized_return(returns, periods_per_year)`

Compound annual growth rate of a series of period returns.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:100`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L100)

---

### `.prices_from_returns(returns)`

Value path starting at 100.0 that compounds each of +returns+.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L107)

---

### `.drawdown_series(prices)`

For each price, [drawdown from the running peak, running peak index].




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:113`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L113)

---

### `.deepest_drawdown_index(drawdowns)`

Index of the first deepest negative drawdown, or nil if none is negative.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:124`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L124)

---

### `.percentiles(sorted_values)`

The MONTE_CARLO_PERCENTILES of a sorted array, keyed by name.




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:130`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L130)

---

### `.standard_normal()`

A standard normal random draw (Box-Muller transform of two rand calls).




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:137`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L137)

---

### `.historical_var(returns, confidence)`

Historical VaR calculation




??? info "Source Location"
    [`lib/sqa/risk_manager.rb:145`](https://github.com/madbomber/sqa/blob/main/lib/sqa/risk_manager.rb#L145)

---

## 📝 Attributes

