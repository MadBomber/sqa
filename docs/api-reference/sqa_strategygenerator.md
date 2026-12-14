# 📦 SQA::StrategyGenerator

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:34`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L34)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.dates_of(stock)`

Date (or timestamp) column values of a stock's DataFrame




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:938`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L938)

---

## 🔨 Instance Methods

### `#stock()`

Returns the value of attribute stock.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:932`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L932)

---

### `#profitable_points()`

Returns the value of attribute profitable_points.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:932`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L932)

---

### `#patterns()`

Returns the value of attribute patterns.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:932`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L932)

---

### `#indicators_config()`

Returns the value of attribute indicators_config.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:932`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L932)

---

### `#initialize(stock:, min_gain_percent: = 10.0, min_loss_percent: = nil, fpop: = 10, inflection_window: = 3, max_fpl_risk: = nil, required_fpl_directions: = nil)`


!!! success "Returns"

    **Type:** `StrategyGenerator`

    

    a new instance of StrategyGenerator

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:943`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L943)

---

### `#discover_patterns(min_pattern_frequency: = 2)`

Main entry point: Discover patterns in historical data




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:960`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L960)

---

### `#generate_strategy(pattern_index: = 0, strategy_type: = :proc)`

Generate a trading strategy from discovered patterns




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:976`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L976)

---

### `#generate_strategies(top_n: = 5, strategy_type: = :class)`

Generate multiple strategies from top N patterns




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:983`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L983)

---

### `#print_patterns(max_patterns: = 10)`

Print discovered patterns




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:990`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L990)

---

### `#export_patterns(filename)`

Export patterns to CSV




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:1004`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L1004)

---

### `#walk_forward_validate(train_size: = 250, test_size: = 60, step_size: = 30)`

Walk-forward validation - discover patterns with time-series cross-validation

Splits data into train/test windows and rolls forward through history
to prevent overfitting. Only keeps patterns that work out-of-sample.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `train_size` | `Integer` | Training window size in days |
    | `test_size` | `Integer` | Testing window size in days |
    | `step_size` | `Integer` | How many days to step forward each iteration |
!!! success "Returns"

    **Type:** `Hash`

    

    Validation results with patterns and performance

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:1023`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L1023)

---

### `#discover_context_aware_patterns(analyze_regime: = true, analyze_seasonal: = true, sector: = nil)`

Discover patterns with context (regime, seasonal, sector)

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `analyze_regime` | `Boolean` | Detect and filter by market regime |
    | `analyze_seasonal` | `Boolean` | Detect seasonal patterns |
    | `sector` | `Symbol` | Sector classification |
!!! success "Returns"

    **Type:** `Array<Pattern>`

    

    Patterns with context metadata

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:1037`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L1037)

---

## 📝 Attributes

### 👁️ `stock` <small>read-only</small>

Returns the value of attribute stock.

### 👁️ `profitable_points` <small>read-only</small>

Returns the value of attribute profitable_points.

### 👁️ `patterns` <small>read-only</small>

Returns the value of attribute patterns.

### 👁️ `indicators_config` <small>read-only</small>

Returns the value of attribute indicators_config.

