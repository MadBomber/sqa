# 🔧 SQA::PortfolioOptimizer::Calc

!!! note "Description"
    Pure portfolio arithmetic behind the optimizers.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/portfolio_optimizer.rb:27`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L27)

## 🏭 Class Methods

### `.period_return(returns_matrix, weights, period_idx)`

Portfolio return in one period: each asset's return times its weight




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L32)

---

### `.add_row_variance(variance, weight_row, weights, covariance_row)`

+variance+ plus one row of w^T * Σ * w, accumulated in order




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:38`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L38)

---

### `.mean(values)`

Arithmetic mean of +values+




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:46`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L46)

---

### `.volatility(asset_returns)`

Population standard deviation of one asset's returns




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:52`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L52)

---

### `.share_order(shares, price)`

Action, share count and signed value of trading +shares+ (negative
to sell) at +price+.




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L60)

---

### `.objective_term(value, weight)`

One objective's contribution: the metric times its weight, scaled up
by 10; 0.0 for an objective that was not requested.




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:67`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L67)

---

### `.annualized(port_returns, variance)`

Annualized mean return and volatility of a portfolio




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:73`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L73)

---

### `.normalize_weights(weights)`

Scale weights so they sum to 1.0




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:82`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L82)

---

### `.deviations(returns, mean, num_periods)`

The first +num_periods+ returns, each less +mean+




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:89`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L89)

---

### `.covariance_row(row_deviations, deviations, num_periods)`

One row of the covariance matrix: +row_deviations+ against each
asset's deviations




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:96`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L96)

---

### `.covariance(deviations_a, deviations_b, num_periods)`

Sample covariance of two assets from their deviations over num_periods




??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:102`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L102)

---

### `.negligible_trade?(difference, price)`

Is a rebalancing move of +difference+ dollars too small (under $1), or
impossible for lack of a +price+?


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/portfolio_optimizer.rb:109`](https://github.com/madbomber/sqa/blob/main/lib/sqa/portfolio_optimizer.rb#L109)

---

## 📝 Attributes

