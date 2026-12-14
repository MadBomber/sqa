# 📦 SQA::Strategy::Consensus

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy/consensus.rb:5`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L5)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.trade(vector)`




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:8`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L8)

---

### `.latest(raw)`

Reduce a raw indicator value to a single Float so strategies work whether
they are handed the latest value (Backtest) or the full series (Stream).
Returns nil for anything non-numeric (e.g. a legacy { trend: } hash).




??? info "Source Location"
    [`lib/sqa/strategy/common.rb:15`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/common.rb#L15)

---

### `.prices_with_at_least(vector, count)`

The vector's price history when it holds at least +count+ prices,
otherwise nil.




??? info "Source Location"
    [`lib/sqa/strategy/common.rb:24`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/common.rb#L24)

---

### `.moving_average_trade(raw, prices, period)`

Shared trend-following logic for moving-average strategies (SMA/EMA).

Accepts two vector shapes via +raw+ (the strategy's indicator value read
off the vector):
  * legacy pre-classified hash: { trend: :up | :down }
  * numeric latest value or full series; otherwise the moving average is
    computed from +prices+ via the given block. Price above its moving
    average is an uptrend (buy); below is a downtrend (sell).

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `raw` | `Hash, Numeric, Array, nil` | indicator value off the vector |
    | `prices` | `Array<Numeric>, nil` | price history |
    | `period` | `Integer` | moving-average period |
!!! success "Returns"

    **Type:** `Symbol`

    

    :buy, :sell, or :hold

??? info "Source Location"
    [`lib/sqa/strategy/common.rb:45`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/common.rb#L45)

---

### `.price_vs_average(price, average)`

Price above its moving average is an uptrend (:buy), below is a
downtrend (:sell); equal or missing values hold.




??? info "Source Location"
    [`lib/sqa/strategy/common.rb:54`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/common.rb#L54)

---

### `.trade_against(vector)`




??? info "Source Location"
    [`lib/sqa/strategy/common.rb:63`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/common.rb#L63)

---

### `.desc()`




??? info "Source Location"
    [`lib/sqa/strategy/common.rb:77`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/common.rb#L77)

---

## 🔨 Instance Methods

### `#initialize(vector)`


!!! success "Returns"

    **Type:** `Consensus`

    

    a new instance of Consensus

??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L12)

---

### `#my_fancy_trader()`




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:17`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L17)

---

### `#consensus()`




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:26`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L26)

---

### `#strat_one()`




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L39)

---

### `#strat_two()`




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:40`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L40)

---

### `#strat_three()`




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:41`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L41)

---

### `#strat_four()`




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L42)

---

### `#strat_five()`




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:43`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L43)

---

### `#random_vote()`

Each strategy casts its own independent random vote.




??? info "Source Location"
    [`lib/sqa/strategy/consensus.rb:46`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/consensus.rb#L46)

---

## 📝 Attributes

