# 📦 SQA::Lab::Mcpt::Result

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/mcpt.rb:25`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L25)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#actual()`

Returns the value of attribute actual


!!! success "Returns"

    **Type:** `Object`

    

    the current value of actual

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:25`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L25)

---

### `#p_value()`

Returns the value of attribute p_value


!!! success "Returns"

    **Type:** `Object`

    

    the current value of p_value

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:25`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L25)

---

### `#distribution()`

Returns the value of attribute distribution


!!! success "Returns"

    **Type:** `Object`

    

    the current value of distribution

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:25`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L25)

---

### `#permutations()`

Returns the value of attribute permutations


!!! success "Returns"

    **Type:** `Object`

    

    the current value of permutations

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:25`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L25)

---

### `#seed()`

Returns the value of attribute seed


!!! success "Returns"

    **Type:** `Object`

    

    the current value of seed

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:25`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L25)

---

### `#valid?()`

False when the strategy never traded (no Sharpe to test).


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:27`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L27)

---

### `#significant?(alpha = ALPHA)`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:29`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L29)

---

### `#histogram(bins = HISTOGRAM_BINS)`


!!! success "Returns"

    **Type:** `Hash`

    

    { edges:, counts: } of the permuted Sharpe distribution

??? info "Source Location"
    [`lib/sqa/lab/mcpt.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/mcpt.rb#L32)

---

## 📝 Attributes

### 👁️ `actual` <small>read-only</small>

Returns the value of attribute actual

### 👁️ `p_value` <small>read-only</small>

Returns the value of attribute p_value

### 👁️ `distribution` <small>read-only</small>

Returns the value of attribute distribution

### 👁️ `permutations` <small>read-only</small>

Returns the value of attribute permutations

### 👁️ `seed` <small>read-only</small>

Returns the value of attribute seed

