# 🔧 SQA::Lab::Allocator

!!! note "Description"
    Capital allocation ACROSS strategies (or assets), and an honest test of it.
    
    An allocator is anything that answers
    
      call(returns, lookback) -> { name => weight }
    
    where `returns` is { name => [daily returns] } for the fitting window.
    Weights are long-only and sum to 1: shorting is expressed by a strategy's
    own signal, never by a negative portfolio weight.
    
    Every built-in is deterministic, so refitting it daily causes no
    spurious turnover. `:equal` is the default on purpose -- a fitted method
    must earn its turnover, and .walk_forward is how it gets the chance.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/allocator.rb:19`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L19)

## 🏭 Class Methods

### `.allocate(method, returns, lookback: = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `method` | `Symbol, #call` | a BUILTIN name or a custom allocator |
    | `returns` | `Hash{String => Array<Float>}` | fitting window |
    | `lookback` | `Integer, nil` | passed to a custom allocator only |
!!! success "Returns"

    **Type:** `Hash{String => Float}`

    

    clean weights summing to exactly 1

??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L42)

---

### `.builtin!(method)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:47`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L47)

---

### `.equal(returns)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:53`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L53)

---

### `.inverse_vol(returns)`

Weight each leg by 1 / volatility; equal weight when nothing varies.




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:56`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L56)

---

### `.sharpe_weighted(returns)`

Weight each leg by its Sharpe when positive; a losing leg gets nothing.
Falls back to equal weight when no leg is positive or history is short.




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:66`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L66)

---

### `.clean(raw, names)`

Normalize raw weights to sum exactly 1 on a 1 bp grid (largest remainder).
No silent repair: a bad allocator fails loudly.




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:76`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L76)

---

### `.check_names!(raw, names)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:84`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L84)

---

### `.check_weights!(values)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:89`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L89)

---

### `.round_to_grid(weights)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:94`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L94)

---

### `.largest_remainders(exact, units)`

Names ordered by how much flooring took away from them (largest first, ties by name).




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:102`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L102)

---

### `.walk_forward(returns, dates, **options)`

Walk-forward test of a weighting METHOD: on each day fit the weights on
the previous `lookback` days only, then earn that day's return with them.
The result is compared with random static-weight portfolios over the
same out-of-sample days -- a reference figure, not a pass/fail gate.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `returns` | `Hash{String => Array<Float>}` | aligned daily returns, one series per leg |
    | `dates` | `Array<Date>` | one date per day |
    | `options` | `Hash` | allocator: (:equal), lookback: (90), random_count: (RANDOM_COUNT), seed: (42) |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:115`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L115)

---

### `.fitted_weights(returns, day_count, settings)`

Weights fitted on each day from `lookback` onwards, using only the days before it.




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:129`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L129)

---

### `.earned_returns(returns, history, lookback)`

The return earned on each out-of-sample day with that day's fitted weights.




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:137`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L137)

---

### `.day_return(weights, returns, day)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:141`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L141)

---

### `.window(returns, from, upto)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:143`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L143)

---

### `.out_of_sample(returns, lookback)`

One series per leg, from `lookback` onwards.




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:146`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L146)

---

### `.check_aligned!(returns, dates, lookback)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:148`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L148)

---

### `.random_reference(matrix, dates, stats, settings)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:154`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L154)

---

### `.turnover(history, periods_per_year)`

Sum of absolute weight changes per year: what a fitted method costs to follow.




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:160`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L160)

---

### `.weight_change(before, after)`




??? info "Source Location"
    [`lib/sqa/lab/allocator.rb:167`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/allocator.rb#L167)

---

## 📝 Attributes

