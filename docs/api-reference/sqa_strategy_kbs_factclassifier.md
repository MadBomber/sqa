# 🔧 SQA::Strategy::KBS::FactClassifier

!!! note "Description"
    Classifies raw indicator values into the symbolic levels the KBS rules
    match on. Every method is a pure function of its arguments.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy/kbs_strategy.rb:334`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L334)

## 🏭 Class Methods

### `.rsi_level(value)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:337`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L337)

---

### `.crossover(fast, slow)`

:bullish when +fast+ crosses above +slow+ over the last two bars,
:bearish when it crosses below, :none otherwise (or too little data).




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:346`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L346)

---

### `.trend_facts(prices)`

Short/medium-term direction and strength of a price series
(at least 20 prices; medium term falls back to short term below 50).




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:363`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L363)

---

### `.price_trend(prices)`

Compare the mean of the second half of +prices+ with the first half.




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:371`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L371)

---

### `.direction_of(before, after)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:378`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L378)

---

### `.trend_strength(prices)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:388`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L388)

---

### `.mean(values)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:398`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L398)

---

### `.sma_crossover_signal(short_sma, long_sma)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:402`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L402)

---

### `.volume_level(current, average)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:409`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L409)

---

### `.stoch_zone(value)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:417`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L417)

---

### `.bollinger_facts(price, upper, lower, middle)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:424`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L424)

---

### `.bb_position(price, lower, upper)`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:428`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L428)

---

## 📝 Attributes

