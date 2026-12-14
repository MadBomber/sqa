# 📦 SQA::StrategyGenerator::Settings

!!! note "Description"
    Discovery settings: the gain/loss thresholds that decide whether an
    inflection point was profitable, the FPOP horizon, the inflection
    window and the optional FPL quality filters.
    loss_threshold is the caller's min_loss_percent, possibly nil.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:213`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L213)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#min_gain_percent()`

Returns the value of attribute min_gain_percent


!!! success "Returns"

    **Type:** `Object`

    

    the current value of min_gain_percent

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:213`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L213)

---

### `#loss_threshold()`

Returns the value of attribute loss_threshold


!!! success "Returns"

    **Type:** `Object`

    

    the current value of loss_threshold

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:213`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L213)

---

### `#fpop()`

Returns the value of attribute fpop


!!! success "Returns"

    **Type:** `Object`

    

    the current value of fpop

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:213`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L213)

---

### `#inflection_window()`

Returns the value of attribute inflection_window


!!! success "Returns"

    **Type:** `Object`

    

    the current value of inflection_window

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:213`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L213)

---

### `#max_fpl_risk()`

Returns the value of attribute max_fpl_risk


!!! success "Returns"

    **Type:** `Object`

    

    the current value of max_fpl_risk

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:213`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L213)

---

### `#required_fpl_directions()`

Returns the value of attribute required_fpl_directions


!!! success "Returns"

    **Type:** `Object`

    

    the current value of required_fpl_directions

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:213`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L213)

---

### `#min_loss_percent()`

Loss threshold, symmetric with the gain threshold unless given




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:216`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L216)

---

### `#risk_exceeded?(fpl_data)`

Optional: Filter by FPL risk (volatility)


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:221`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L221)

---

### `#direction_rejected?(fpl_data)`

Optional: Filter by FPL direction


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:226`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L226)

---

### `#gain?(percent)`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:230`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L230)

---

### `#loss?(percent)`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:234`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L234)

---

### `#training_settings()`

Settings a walk-forward training-window generator inherits
(the loss threshold reverts to symmetric)




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:240`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L240)

---

## 📝 Attributes

### 👁️ `min_gain_percent` <small>read-only</small>

Returns the value of attribute min_gain_percent

### 👁️ `loss_threshold` <small>read-only</small>

Returns the value of attribute loss_threshold

### 👁️ `fpop` <small>read-only</small>

Returns the value of attribute fpop

### 👁️ `inflection_window` <small>read-only</small>

Returns the value of attribute inflection_window

### 👁️ `max_fpl_risk` <small>read-only</small>

Returns the value of attribute max_fpl_risk

### 👁️ `required_fpl_directions` <small>read-only</small>

Returns the value of attribute required_fpl_directions

