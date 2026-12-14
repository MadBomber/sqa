# 🔧 SQA::MultiTimeframe::Analysis

!!! note "Description"
    Pure price-series analysis behind the timeframe comparisons.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/multi_timeframe.rb:25`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L25)

## 🏭 Class Methods

### `.trend_direction(prices, lookback)`

Simple trend: the latest price against the mean of the last
+lookback+ prices (2% band).


!!! success "Returns"

    **Type:** `Symbol`

    

    :up, :down, or :sideways

??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:46`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L46)

---

### `.with_alignment(trends)`

+trends+ ({ timeframe => trend }) plus their .alignment.




??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L61)

---

### `.alignment(trends)`

Whether every trend agrees, and the shared direction.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `trends` | `Array<Symbol>` |  |
!!! success "Returns"

    **Type:** `Hash`

    

    { aligned: Boolean, direction: :bullish/:bearish/:mixed }

??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:69`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L69)

---

### `.higher_trend(prices)`

:up when the latest price is above the mean of the last 10, else :down.




??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:84`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L84)

---

### `.divergence(prices)`

Price vs RSI(14) direction over the last 10 periods, or nil when
there are too few prices (or RSI values) to compare.


!!! success "Returns"

    **Type:** `Symbol, nil`

    

??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:93`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L93)

---

### `.consensus(signals)`

Two or more agreeing signals confirm a :buy or :sell.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `signals` | `Array<Symbol>` |  |
!!! success "Returns"

    **Type:** `Hash`

    

    { confirmed: Boolean, consensus: Symbol }

??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:106`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L106)

---

### `.tagged_levels(prices, timeframe)`

Support and resistance levels of +prices+, each tagged with +timeframe+.


!!! success "Returns"

    **Type:** `Hash`

    

    { support: [{ price:, timeframe: }], resistance: [...] }

??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:123`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L123)

---

### `.tag_levels(level_prices, timeframe)`




??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:127`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L127)

---

### `.find_levels(prices)`

Find support/resistance levels using local extrema

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price array |
!!! success "Returns"

    **Type:** `Hash`

    

    Support and resistance levels

??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:135`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L135)

---

### `.local_extremes(prices, comparison)`

Prices that compare true (by +comparison+, e.g. :<= for a minimum)
against every price within LEVEL_WINDOW bars on both sides.




??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:143`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L143)

---

### `.extreme?(prices, idx, comparison)`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:149`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L149)

---

### `.cluster_levels(levels, tolerance)`

Cluster similar levels across timeframes

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `levels` | `Array<Hash>` | Levels with { price:, timeframe: } |
    | `tolerance` | `Float` | Price tolerance |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    Clustered levels, strongest (most timeframes) first

??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:160`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L160)

---

### `.add_to_clusters(clusters, level, tolerance)`

Add +level+ to the first cluster within +tolerance+ of its price, or
start a new cluster.




??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:167`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L167)

---

### `.join_cluster(cluster, level)`

Add +level+ to +cluster+, updating its count and average price.




??? info "Source Location"
    [`lib/sqa/multi_timeframe.rb:176`](https://github.com/madbomber/sqa/blob/main/lib/sqa/multi_timeframe.rb#L176)

---

## 📝 Attributes

