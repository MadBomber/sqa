# 🔧 SQA::Lab::Mcpt

!!! note "Description"
    Monte Carlo Permutation Test for strategy edge.
    
    Null hypothesis: the bars this strategy chose to be invested in are no
    better than bars chosen at random. The forward-return series is shuffled
    `n` times while the POSITION series stays fixed, so turnover -- and with
    it the cost drag -- is identical in every permutation. (Shuffling the
    positions instead multiplies the number of trades, buries every
    permutation in fees and makes any strategy look significant.)
    
    p-value = fraction of permuted Sharpes >= the actual Sharpe.
    
    The actual Sharpe here is scored close-to-close on the same basis as the
    permutations, so it need not equal the backtest's own Sharpe.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/mcpt.rb:19`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L19)

## 🏭 Class Methods

### `.run(closes:, positions:, fee:, **options)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `closes` | `Array<Float>` |  |
    | `positions` | `Array<Numeric, nil>` | target weight per bar (same length) |
    | `fee` | `Float` | per-side cost -- required, never defaulted to 0 |
    | `options` | `Hash` | n: [Integer] permutations (DEFAULT_PERMUTATIONS),
seed: [Integer] RNG seed, so a p-value is reproducible (42),
periods_per_year: [Float] (252.0) |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:57`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L57)

---

### `.permute(scorer, forward, actual, settings)`

Score `settings.n` shuffles of the forward returns against the actual Sharpe.




??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:71`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L71)

---

### `.forward_returns(closes)`

Return earned by holding from bar t's close to bar t+1's close.




??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:80`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L80)

---

### `.cost_series(sized, fee)`




??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:84`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L84)

---

### `.sharpe(sized, costs, returns, periods_per_year)`

Annualized Sharpe of sized * returns - costs; nil when there is no variance.
Sums run left to right on purpose: Array#sum's compensated summation
would shift p-values in the last digits.




??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:96`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L96)

---

### `.annualized_sharpe(values, periods_per_year)`

Annualized Sharpe of per-bar `values`; nil when there is no variance.




??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:101`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L101)

---

### `.histogram(values, bins)`




??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:108`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L108)

---

### `.histogram_range(values)`

The min and max of `values`, widened by 0.5 each way when they are equal.




??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L117)

---

### `.bin_counts(values, low, width, bins)`




??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:122`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L122)

---

## 📝 Attributes

