# 📦 SQA::StrategyGenerator::Pattern

!!! note "Description"
    Represents a discovered indicator pattern

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:71`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L71)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#conditions()`

Returns the value of attribute conditions.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#conditions=(value)`

Sets the attribute conditions

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute conditions to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#frequency()`

Returns the value of attribute frequency.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#frequency=(value)`

Sets the attribute frequency

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute frequency to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#avg_gain()`

Returns the value of attribute avg_gain.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#avg_gain=(value)`

Sets the attribute avg_gain

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute avg_gain to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#avg_holding_days()`

Returns the value of attribute avg_holding_days.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#avg_holding_days=(value)`

Sets the attribute avg_holding_days

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute avg_holding_days to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#success_rate()`

Returns the value of attribute success_rate.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#success_rate=(value)`

Sets the attribute success_rate

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute success_rate to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#occurrences()`

Returns the value of attribute occurrences.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#occurrences=(value)`

Sets the attribute occurrences

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute occurrences to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#context()`

Returns the value of attribute context.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#context=(value)`

Sets the attribute context

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute context to. |


??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L72)

---

### `#initialize(conditions: = {})`


!!! success "Returns"

    **Type:** `Pattern`

    

    a new instance of Pattern

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:76`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L76)

---

### `#to_s()`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:86`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L86)

---

### `#update_statistics(total_points)`

Average gain and holding period over the occurrences, and the
success rate against all profitable points.

Simplified: the success rate uses frequency as a proxy; in
production you'd backtest the pattern.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:97`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L97)

---

### `#report(number)`

Multi-line console report for this pattern, numbered from 1




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:104`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L104)

---

### `#csv_row(number)`

One CSV row for this pattern, numbered from 1




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:119`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L119)

---

## 📝 Attributes

### 🔄 `conditions` <small>read/write</small>

Returns the value of attribute conditions.

### 🔄 `frequency` <small>read/write</small>

Returns the value of attribute frequency.

### 🔄 `avg_gain` <small>read/write</small>

Returns the value of attribute avg_gain.

### 🔄 `avg_holding_days` <small>read/write</small>

Returns the value of attribute avg_holding_days.

### 🔄 `success_rate` <small>read/write</small>

Returns the value of attribute success_rate.

### 🔄 `occurrences` <small>read/write</small>

Returns the value of attribute occurrences.

### 🔄 `context` <small>read/write</small>

Returns the value of attribute context.

