# 📦 SQA::Lab::Trades::OpenTrade

!!! note "Description"
    A trade being built during one pass: mutable on purpose.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/trades.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L49)
    
    **Inherits from:** `Struct`

## 🔨 Instance Methods

### `#side=(value)`

Sets the attribute side

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Object` | the value to set the attribute side to. |
!!! success "Returns"

    **Type:** `Object`

    

    the newly set value

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L49)

---

### `#side()`

Returns the value of attribute side


!!! success "Returns"

    **Type:** `Object`

    

    the current value of side

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L49)

---

### `#entry=(value)`

Sets the attribute entry

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Object` | the value to set the attribute entry to. |
!!! success "Returns"

    **Type:** `Object`

    

    the newly set value

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L49)

---

### `#entry()`

Returns the value of attribute entry


!!! success "Returns"

    **Type:** `Object`

    

    the current value of entry

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L49)

---

### `#legs=(value)`

Sets the attribute legs

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Object` | the value to set the attribute legs to. |
!!! success "Returns"

    **Type:** `Object`

    

    the newly set value

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L49)

---

### `#legs()`

Returns the value of attribute legs


!!! success "Returns"

    **Type:** `Object`

    

    the current value of legs

??? info "Source Location"
    [`lib/sqa/lab/trades.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L49)

---

### `#add(step)`

The first bar added is the entry bar.




??? info "Source Location"
    [`lib/sqa/lab/trades.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L51)

---

### `#finish(exit_date, final_leg, open:)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `exit_date` | `Date` | the exit bar's date (the last date when still open) |
    | `final_leg` | `Float, nil` | the exit bar's contribution, if exited at an open |
    | `open` | `Boolean` | true when the data ended with the trade still open |


??? info "Source Location"
    [`lib/sqa/lab/trades.rb:56`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/trades.rb#L56)

---

## 📝 Attributes

### 🔄 `side` <small>read/write</small>

Returns the value of attribute side

### 🔄 `entry` <small>read/write</small>

Returns the value of attribute entry

### 🔄 `legs` <small>read/write</small>

Returns the value of attribute legs

