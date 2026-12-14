# 📦 SQA::Lab::Axis

!!! note "Description"
    One scan axis: a parameter name and its values.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/evaluation.rb:20`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L20)
    
    **Inherits from:** `Data`

## 🏭 Class Methods

### `.from(spec, current)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `spec` | `Hash` | { name:, values: } or { name:, lo:, hi:, integer:, floor: } |
    | `current` | `Numeric` | the strategy's current value, always kept on the grid |


??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:23`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L23)

---

## 🔨 Instance Methods

### `#name()`

Returns the value of attribute name


!!! success "Returns"

    **Type:** `Object`

    

    the current value of name

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:20`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L20)

---

### `#values()`

Returns the value of attribute values


!!! success "Returns"

    **Type:** `Object`

    

    the current value of values

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:20`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L20)

---

### `#floor()`

Returns the value of attribute floor


!!! success "Returns"

    **Type:** `Object`

    

    the current value of floor

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:20`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L20)

---

## 📝 Attributes

### 👁️ `name` <small>read-only</small>

Returns the value of attribute name

### 👁️ `values` <small>read-only</small>

Returns the value of attribute values

### 👁️ `floor` <small>read-only</small>

Returns the value of attribute floor

