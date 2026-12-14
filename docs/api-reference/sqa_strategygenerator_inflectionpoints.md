# 🔧 SQA::StrategyGenerator::InflectionPoints

!!! note "Description"
    Local minima and maxima of a price series

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:246`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L246)

## 🏭 Class Methods

### `.detect(prices, window)`

Indices whose price is <= (minimum) or >= (maximum) every price
within `window` on both sides




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:249`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L249)

---

### `.inflection?(prices, idx, window)`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:253`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L253)

---

## 📝 Attributes

