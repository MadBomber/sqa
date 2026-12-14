# 📦 SQA::StrategyGenerator::PatternContext

!!! note "Description"
    Pattern Context - metadata about when/where pattern is valid

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:138`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L138)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#market_regime()`

Returns the value of attribute market_regime.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#market_regime=(value)`

Sets the attribute market_regime

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute market_regime to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#valid_months()`

Returns the value of attribute valid_months.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#valid_months=(value)`

Sets the attribute valid_months

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute valid_months to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#valid_quarters()`

Returns the value of attribute valid_quarters.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#valid_quarters=(value)`

Sets the attribute valid_quarters

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute valid_quarters to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#discovered_period()`

Returns the value of attribute discovered_period.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#discovered_period=(value)`

Sets the attribute discovered_period

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute discovered_period to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#validation_period()`

Returns the value of attribute validation_period.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#validation_period=(value)`

Sets the attribute validation_period

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute validation_period to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#stability_score()`

Returns the value of attribute stability_score.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#stability_score=(value)`

Sets the attribute stability_score

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute stability_score to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#sector()`

Returns the value of attribute sector.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#sector=(value)`

Sets the attribute sector

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute sector to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#volatility_regime()`

Returns the value of attribute volatility_regime.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#volatility_regime=(value)`

Sets the attribute volatility_regime

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute volatility_regime to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L139)

---

### `#initialize()`


!!! success "Returns"

    **Type:** `PatternContext`

    

    a new instance of PatternContext

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:143`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L143)

---

### `#valid?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:154`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L154)

---

### `#summary()`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:158`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L158)

---

### `#valid_for?(date: = nil, regime: = nil, sector: = nil)`

Check if pattern is valid for given date and conditions


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:168`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L168)

---

### `#apply_regime(regime_data)`

Copy market regime and volatility from SQA::MarketRegime.detect output




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:176`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L176)

---

### `#apply_seasonality(seasonal_data)`

Copy best months/quarters from SQA::SeasonalAnalyzer.analyze output




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:182`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L182)

---

## 📝 Attributes

### 🔄 `market_regime` <small>read/write</small>

Returns the value of attribute market_regime.

### 🔄 `valid_months` <small>read/write</small>

Returns the value of attribute valid_months.

### 🔄 `valid_quarters` <small>read/write</small>

Returns the value of attribute valid_quarters.

### 🔄 `discovered_period` <small>read/write</small>

Returns the value of attribute discovered_period.

### 🔄 `validation_period` <small>read/write</small>

Returns the value of attribute validation_period.

### 🔄 `stability_score` <small>read/write</small>

Returns the value of attribute stability_score.

### 🔄 `sector` <small>read/write</small>

Returns the value of attribute sector.

### 🔄 `volatility_regime` <small>read/write</small>

Returns the value of attribute volatility_regime.

