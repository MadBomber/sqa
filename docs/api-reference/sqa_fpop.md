# 🔧 SQA::FPOP

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/fpop.rb:28`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L28)

## 🏭 Class Methods

### `.fpl(price, fpop: = 14)`

Calculate Future Period Loss/Profit for each point in price series

For each price point, looks ahead fpop periods and calculates:
- Minimum percentage change (worst loss)
- Maximum percentage change (best gain)

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `price` | `Array<Numeric>` | Array of prices |
    | `fpop` | `Integer` | Future Period of Performance (days to look ahead) |
!!! success "Returns"

    **Type:** `Array<Array<Float, Float>>`

    

    Array of [min_delta, max_delta] pairs
!!! example "Usage Examples"

    ```ruby
    SQA::FPOP.fpl([100, 105, 95, 110], fpop: 2)
    # => [[-5.0, 5.0], [-9.52, 4.76], [15.79, 15.79]]
    ```
??? info "Source Location"
    [`lib/sqa/fpop.rb:52`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L52)

---

### `.delta_range(prices, index, fpop)`

[min, max] percentage change from prices[index] over the next +fpop+ prices.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `prices` | `Array<Float>` | Price series |
    | `index` | `Integer` | Position of the reference price (not the last) |
    | `fpop` | `Integer` | Future Period of Performance |
!!! success "Returns"

    **Type:** `Array<Float, Float>`

    

??? info "Source Location"
    [`lib/sqa/fpop.rb:68`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L68)

---

### `.percent_deltas(current_price, future_prices)`

Percentage change from +current_price+ to each of +future_prices+.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `current_price` | `Float` | Reference price |
    | `future_prices` | `Array<Float>` | Prices to compare against it |
!!! success "Returns"

    **Type:** `Array<Float>`

    

    Percentage deltas

??? info "Source Location"
    [`lib/sqa/fpop.rb:78`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L78)

---

### `.fpl_analysis(price, fpop: = 14)`

Perform comprehensive FPL analysis with risk metrics and classification

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `price` | `Array<Numeric>` | Array of prices |
    | `fpop` | `Integer` | Future Period of Performance |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    Array of analysis hashes containing:
- :min_delta - Worst percentage loss during fpop
- :max_delta - Best percentage gain during fpop
- :risk - Volatility range (max - min)
- :direction - Movement classification (:UP, :DOWN, :UNCERTAIN, :FLAT)
- :magnitude - Average expected movement
- :interpretation - Human-readable summary
!!! example "Usage Examples"

    ```ruby
    analysis = SQA::FPOP.fpl_analysis([100, 110, 120], fpop: 2)
    analysis.first
    # => {
    #   min_delta: 10.0,
    #   max_delta: 20.0,
    #   risk: 10.0,
    #   direction: :UP,
    #   magnitude: 15.0,
    #   interpretation: "UP: 15.0% (±5.0% risk)"
    # }
    ```
??? info "Source Location"
    [`lib/sqa/fpop.rb:106`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L106)

---

### `.determine_direction(min_delta, max_delta)`

Determine directional bias from min/max deltas

A delta of exactly zero means the price touched (but did not cross)
the current price, so a window that only rises is :UP and one that
only falls is :DOWN. Only (0, 0) is :FLAT.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `min_delta` | `Float` | Minimum percentage change |
    | `max_delta` | `Float` | Maximum percentage change |
!!! success "Returns"

    **Type:** `Symbol`

    

    :UP, :DOWN, :UNCERTAIN, or :FLAT

??? info "Source Location"
    [`lib/sqa/fpop.rb:133`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L133)

---

### `.calculate_magnitude(min_delta, max_delta)`

Calculate average expected movement (magnitude)

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `min_delta` | `Float` | Minimum percentage change |
    | `max_delta` | `Float` | Maximum percentage change |
!!! success "Returns"

    **Type:** `Float`

    

    Average of min and max deltas

??? info "Source Location"
    [`lib/sqa/fpop.rb:143`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L143)

---

### `.build_interpretation(min_delta, max_delta)`

Build human-readable interpretation string

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `min_delta` | `Float` | Minimum percentage change |
    | `max_delta` | `Float` | Maximum percentage change |
!!! success "Returns"

    **Type:** `String`

    

    Formatted interpretation

??? info "Source Location"
    [`lib/sqa/fpop.rb:153`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L153)

---

### `.filter_by_quality(analysis, min_magnitude: = nil, max_risk: = nil, directions: = %i[UP DOWN UNCERTAIN FLAT]))`

Filter FPL analysis results by criteria

Useful for finding high-quality trading opportunities

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `analysis` | `Array<Hash>` | FPL analysis results |
    | `min_magnitude` | `Float` | Minimum average movement (default: nil) |
    | `max_risk` | `Float` | Maximum acceptable risk (default: nil) |
    | `directions` | `Array<Symbol>` | Acceptable directions (default: [:UP, :DOWN, :UNCERTAIN, :FLAT]) |
!!! success "Returns"

    **Type:** `Array<Integer>`

    

    Indices of points that meet criteria
!!! example "Usage Examples"

    ```ruby
    analysis = SQA::FPOP.fpl_analysis(prices, fpop: 10)
    indices = SQA::FPOP.filter_by_quality(
      analysis,
      min_magnitude: 5.0,
      max_risk: 10.0,
      directions: [:UP]
    )
    ```
??? info "Source Location"
    [`lib/sqa/fpop.rb:180`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L180)

---

### `.risk_reward_ratios(analysis)`

Calculate risk-reward ratio for each analysis point

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `analysis` | `Array<Hash>` | FPL analysis results |
!!! success "Returns"

    **Type:** `Array<Float>`

    

    Risk-reward ratios (magnitude / risk)

??? info "Source Location"
    [`lib/sqa/fpop.rb:199`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fpop.rb#L199)

---

## 📝 Attributes

