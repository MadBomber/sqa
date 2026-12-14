# 🔧 SQA::Backtest::Metrics

!!! note "Description"
    Performance and trade statistics, as plain functions of their inputs.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/backtest.rb:127`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L127)

## 🏭 Class Methods

### `.sharpe(returns)`

Annualized Sharpe of daily `returns` (risk-free rate 0); 0.0 when they do not vary.




??? info "Source Location"
    [`lib/sqa/backtest.rb:131`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L131)

---

### `.mean(values)`




??? info "Source Location"
    [`lib/sqa/backtest.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L139)

---

### `.varies?(returns)`

True when there are returns and not all of them are zero.


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/backtest.rb:142`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L142)

---

### `.period_returns(values)`

Fractional change from each value to the next.




??? info "Source Location"
    [`lib/sqa/backtest.rb:145`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L145)

---

### `.round_trip_pls(trades)`

P&L per completed trade, matching buys with sells by order.




??? info "Source Location"
    [`lib/sqa/backtest.rb:148`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L148)

---

### `.with_action(trades, action)`




??? info "Source Location"
    [`lib/sqa/backtest.rb:153`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L153)

---

### `.round_trip_pl(buy, sell)`

Profit or loss of one buy/sell pair, after both commissions.




??? info "Source Location"
    [`lib/sqa/backtest.rb:156`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L156)

---

### `.trade_statistics(trade_pls)`

Win/loss counts, win rate, average win and loss, and profit factor of
completed-trade P&Ls (at least one).


!!! success "Returns"

    **Type:** `Hash{Symbol => Numeric}`

    

    keyed by Results attribute

??? info "Source Location"
    [`lib/sqa/backtest.rb:161`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L161)

---

### `.average(values)`




??? info "Source Location"
    [`lib/sqa/backtest.rb:169`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L169)

---

### `.profit_factor(total_wins, total_losses)`

Gross wins over gross losses; infinite with wins and no losses.




??? info "Source Location"
    [`lib/sqa/backtest.rb:172`](https://github.com/madbomber/sqa/blob/main/lib/sqa/backtest.rb#L172)

---

## 📝 Attributes

