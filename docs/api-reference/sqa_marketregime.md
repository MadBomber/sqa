# 🔧 SQA::MarketRegime

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/market_regime.rb:17`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L17)

## 🏭 Class Methods

### `.detect(stock, lookback: = nil, window: = nil)`

Detect current market regime for a stock

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stock` | `SQA::Stock` | Stock to analyze |
    | `lookback` | `Integer` | Days to look back for regime detection |
    | `window` | `Integer` | Alias for lookback (for backward compatibility) |
!!! success "Returns"

    **Type:** `Hash`

    

    Regime metadata with both symbolic and numeric values

??? info "Source Location"
    [`lib/sqa/market_regime.rb:26`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L26)

---

### `.scored_regime(prices)`

Symbolic and numeric trend, volatility and strength classifications
of +prices+.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
!!! success "Returns"

    **Type:** `Hash`

    

    { type:, trend_score:, volatility:, volatility_score:, strength:, strength_score: }

??? info "Source Location"
    [`lib/sqa/market_regime.rb:40`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L40)

---

### `.labeled(name, data)`

A { type:, score: } classification keyed as +name+ and "+name+_score".

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `name` | `Symbol` | e.g. :volatility |
    | `data` | `Hash` | { type: Symbol, score: Float } |
!!! success "Returns"

    **Type:** `Hash`

    

??? info "Source Location"
    [`lib/sqa/market_regime.rb:54`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L54)

---

### `.lookback_period(lookback, window)`

Accept both lookback and window for backward compatibility:
lookback takes precedence if both are provided; 60 when neither is.


!!! success "Returns"

    **Type:** `Integer`

    

??? info "Source Location"
    [`lib/sqa/market_regime.rb:63`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L63)

---

### `.detect_history(stock, window: = 60)`

Detect market regimes across entire history

Splits historical data into regime periods

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stock` | `SQA::Stock` | Stock to analyze |
    | `window` | `Integer` | Rolling window for regime detection |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    Array of regime periods

??? info "Source Location"
    [`lib/sqa/market_regime.rb:75`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L75)

---

### `.regime_starts(prices, window)`

Where each trend regime begins: the trend of every rolling window of
window + 1 prices, kept only where it differs from the previous one.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
    | `window` | `Integer` | Rolling window size |
!!! success "Returns"

    **Type:** `Array<Array(Integer, Symbol)>`

    

    [start_index, regime_type] pairs

??? info "Source Location"
    [`lib/sqa/market_regime.rb:91`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L91)

---

### `.window_trend(prices, i, window)`

Trend of the window + 1 prices ending at index +i+.


!!! success "Returns"

    **Type:** `Symbol`

    

??? info "Source Location"
    [`lib/sqa/market_regime.rb:101`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L101)

---

### `.regime_period(prices, type, start, next_start, window)`

One regime period running from +start+ up to the next regime's start
(or the end of +prices+). Its volatility is that of the rolling window
where the next regime begins, or of the remaining prices for the last
regime.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
    | `type` | `Symbol` | Regime type |
    | `start` | `Integer` | Index where this regime begins |
    | `next_start` | `Integer, nil` | Index where the next regime begins |
    | `window` | `Integer` | Rolling window size |
!!! success "Returns"

    **Type:** `Hash`

    

    Regime period

??? info "Source Location"
    [`lib/sqa/market_regime.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L117)

---

### `.detect_trend_with_score(prices)`

Classify regime type based on trend with numeric score

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
!!! success "Returns"

    **Type:** `Hash`

    

    { type: Symbol, score: Float }

??? info "Source Location"
    [`lib/sqa/market_regime.rb:135`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L135)

---

### `.trend_type(pct_above_sma, sma_short, sma_long)`

Bull when price is >5% above the long SMA and the short SMA leads,
bear when >5% below and the short SMA trails, sideways otherwise.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `pct_above_sma` | `Float` | Percent of price above the long SMA |
    | `sma_short` | `Float` | Short simple moving average |
    | `sma_long` | `Float` | Long simple moving average |
!!! success "Returns"

    **Type:** `Symbol`

    

    :bull, :bear, or :sideways

??? info "Source Location"
    [`lib/sqa/market_regime.rb:160`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L160)

---

### `.percent_above(price, average)`

Percent by which +price+ is above +average+ (negative when below).


!!! success "Returns"

    **Type:** `Float`

    

??? info "Source Location"
    [`lib/sqa/market_regime.rb:174`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L174)

---

### `.mean(values)`

Arithmetic mean of +values+.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `values` | `Array<Numeric>` |  |
!!! success "Returns"

    **Type:** `Float`

    

??? info "Source Location"
    [`lib/sqa/market_regime.rb:183`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L183)

---

### `.detect_trend(prices)`

Classify regime type based on trend (backward compatibility)

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
!!! success "Returns"

    **Type:** `Symbol`

    

    :bull, :bear, or :sideways

??? info "Source Location"
    [`lib/sqa/market_regime.rb:192`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L192)

---

### `.detect_volatility_with_score(prices)`

Detect volatility regime with numeric score

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
!!! success "Returns"

    **Type:** `Hash`

    

    { type: Symbol, score: Float }

??? info "Source Location"
    [`lib/sqa/market_regime.rb:201`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L201)

---

### `.volatility_type(avg_volatility)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `avg_volatility` | `Float` | Average absolute daily return, in percent |
!!! success "Returns"

    **Type:** `Symbol`

    

    :low (<1), :medium (<2.5), or :high

??? info "Source Location"
    [`lib/sqa/market_regime.rb:214`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L214)

---

### `.detect_volatility(prices)`

Detect volatility regime (backward compatibility)

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
!!! success "Returns"

    **Type:** `Symbol`

    

    :low, :medium, or :high

??? info "Source Location"
    [`lib/sqa/market_regime.rb:229`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L229)

---

### `.detect_strength_with_score(prices)`

Detect trend strength with numeric score

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
!!! success "Returns"

    **Type:** `Hash`

    

    { type: Symbol, score: Float }

??? info "Source Location"
    [`lib/sqa/market_regime.rb:238`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L238)

---

### `.directional_percent(prices)`

Percent of day-over-day moves in the dominant direction (a flat day
counts as down).

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array (at least 2) |
!!! success "Returns"

    **Type:** `Float`

    

??? info "Source Location"
    [`lib/sqa/market_regime.rb:253`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L253)

---

### `.up_day_count(prices)`

Number of day-over-day price increases.


!!! success "Returns"

    **Type:** `Integer`

    

??? info "Source Location"
    [`lib/sqa/market_regime.rb:263`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L263)

---

### `.strength_type(directional_pct)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `directional_pct` | `Float` | Percent of days moving in the dominant direction |
!!! success "Returns"

    **Type:** `Symbol`

    

    :strong (>70), :moderate (>55), or :weak

??? info "Source Location"
    [`lib/sqa/market_regime.rb:270`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L270)

---

### `.detect_strength(prices)`

Detect trend strength (backward compatibility)

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
!!! success "Returns"

    **Type:** `Symbol`

    

    :weak, :moderate, or :strong

??? info "Source Location"
    [`lib/sqa/market_regime.rb:285`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L285)

---

### `.split_by_regime(stock)`

Split data by regime

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stock` | `SQA::Stock` | Stock to analyze |
!!! success "Returns"

    **Type:** `Hash`

    

    Data grouped by regime type

??? info "Source Location"
    [`lib/sqa/market_regime.rb:294`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L294)

---

### `.regime_slice(prices, regime)`

A regime period's prices with its index range and duration.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Full price array |
    | `regime` | `Hash` | Period from .detect_history |
!!! success "Returns"

    **Type:** `Hash`

    

    { prices:, start_index:, end_index:, duration: }

??? info "Source Location"
    [`lib/sqa/market_regime.rb:309`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_regime.rb#L309)

---

## 📝 Attributes

