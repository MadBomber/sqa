# 🔧 SQA::Lab::Benchmark

!!! note "Description"
    What a strategy has to beat.
    
    * buy_and_hold: the instrument itself, bought at the first close, no fees.
    * random_portfolios: for multi-asset strategies, `n` random constant-mix
      portfolios over the same universe -- "beats N%" of them is a far more
      honest headline than a return figure on its own.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/benchmark.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L12)

## 🏭 Class Methods

### `.buy_and_hold(bars)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `bars` | `Bars` |  |
!!! success "Returns"

    **Type:** `Stats::Summary`

    

    buy-and-hold over the same bars

??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:27`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L27)

---

### `.random_portfolios(returns_matrix, dates, **options)`

Compare a strategy with `n` random long-only portfolios.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `returns_matrix` | `Array<Array<Float>>` | one return series per asset |
    | `dates` | `Array<Date>` | one date per bar |
    | `options` | `Hash` | strategy_return: [Float] strategy total return (required),
strategy_sharpe: [Float] (required), n: (1000), seed: (42),
held: [Numeric, nil] the strategy's typical number of names; sets how
concentrated the random portfolios are. nil = uniform on the simplex. |
!!! success "Returns"

    **Type:** `RandomResult`

    

??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L42)

---

### `.summarize_random(stats, alpha, request)`




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L51)

---

### `.return_percentiles(totals)`




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L60)

---

### `.beats(sorted, value)`

Strictly-less-than: a tie is not a win.




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:65`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L65)

---

### `.mix(returns_matrix, weights)`

Per-bar return of a constant-mix portfolio rebalanced every bar.




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:68`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L68)

---

### `.weighted_return(returns_matrix, weights, bar)`




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:73`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L73)

---

### `.dirichlet_alpha(held, assets)`

Symmetric Dirichlet concentration whose expected effective holdings
(1 / E[sum of squared weights]) equal `held` out of `assets` names.




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:79`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L79)

---

### `.dirichlet(size, alpha, rng)`

One draw from a symmetric Dirichlet: normalized Gamma(alpha, 1) variates.




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:86`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L86)

---

### `.gamma(shape, rng)`

Gamma(shape, 1) by Marsaglia & Tsang; shapes below 1 use the boost
Gamma(a) = Gamma(a + 1) * U^(1/a).




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:94`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L94)

---

### `.standard_normal(rng)`

Box-Muller.




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:108`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L108)

---

### `.percentile(sorted, pct)`

Linear-interpolated percentile of an ascending array.




??? info "Source Location"
    [`lib/sqa/lab/benchmark.rb:113`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/benchmark.rb#L113)

---

## 📝 Attributes

