# 🔧 SQA::Stream::Support

!!! note "Description"
    Stateless helpers: strategy execution, vote counting, price range.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/stream.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L55)

## 🏭 Class Methods

### `.run_strategy(strategy, vector)`

One strategy's signal for +vector+: a Class is asked to .trade, a
callable is called, anything else (or a failure) holds.




??? info "Source Location"
    [`lib/sqa/stream.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L60)

---

### `.consensus_signal(signals)`

Determine consensus signal from multiple strategy outputs




??? info "Source Location"
    [`lib/sqa/stream.rb:74`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L74)

---

### `.price_range(prices)`

Min, max and range of +prices+ (nil when empty)




??? info "Source Location"
    [`lib/sqa/stream.rb:91`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L91)

---

## 📝 Attributes

