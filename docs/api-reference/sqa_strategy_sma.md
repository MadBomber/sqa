# 📦 SQA::Strategy::SMA

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy/sma.rb:6`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/sma.rb#L6)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.trade(vector)`

Trade the trend around a 20-period SMA.

Accepts two vector shapes:
  * legacy pre-classified hash: vector.sma = { trend: :up | :down }
    (previously this read vector.rsi by mistake — fixed)
  * numeric: vector.sma is the latest SMA value (Stream) — otherwise the
    SMA is computed from vector.prices. Price above its SMA is an uptrend
    (buy); below is a downtrend (sell).




??? info "Source Location"
    [`lib/sqa/strategy/sma.rb:19`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/sma.rb#L19)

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

## 📝 Attributes

