# 🔧 SQA::Lab::Lookahead

!!! note "Description"
    Truncation-invariance test for look-ahead bias.
    
    A causal signal's value on bar t cannot depend on anything after t, so
    cutting the tail off the history must leave every earlier signal
    unchanged. This re-runs the signal on several truncated copies of the
    bars (always including "drop the last bar") and compares the overlap.
    
    Verdicts:
      :pass  -- every truncation reproduced the full-history signal
      :leak  -- a reproduced difference: the signal reads the future
      :skip  -- the signal is not deterministic, so nothing can be concluded.
                A skip is NOT a pass and must be reported as "not verified".

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/lookahead.rb:18`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/lookahead.rb#L18)

## 🏭 Class Methods

### `.check(bars, signal:, warmup: = 0, cuts: = CUTS, seed: = 42)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `bars` | `Bars` |  |
    | `signal` | `#call` | (bars) -> positions |
    | `warmup` | `Integer` | leading bars ignored in the comparison |
    | `cuts` | `Integer` | most truncations to try (always includes dropping the last bar) |
    | `seed` | `Integer` | seeds the random cut lengths |
!!! success "Returns"

    **Type:** `Result`

    

??? info "Source Location"
    [`lib/sqa/lab/lookahead.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/lookahead.rb#L36)

---

### `.result(verdict, points, cut: = nil, index: = nil, date: = nil)`




??? info "Source Location"
    [`lib/sqa/lab/lookahead.rb:48`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/lookahead.rb#L48)

---

### `.cut_points(size, warmup, count, seed)`

Seeded-random cut lengths in the back two thirds of the history, plus
"everything but the last bar".




??? info "Source Location"
    [`lib/sqa/lab/lookahead.rb:54`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/lookahead.rb#L54)

---

### `.same?(left, right, from, upto)`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/lookahead.rb:63`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/lookahead.rb#L63)

---

### `.first_difference(left, right, from, upto)`

Index of the first bar in [from, upto) where the two series disagree.




??? info "Source Location"
    [`lib/sqa/lab/lookahead.rb:66`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/lookahead.rb#L66)

---

## 📝 Attributes

