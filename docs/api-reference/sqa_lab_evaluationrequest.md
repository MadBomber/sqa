# 📦 SQA::Lab::EvaluationRequest

!!! note "Description"
    The arguments of Lab.evaluate. See there for each field.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)
    
    **Inherits from:** `Data`

## 🏭 Class Methods

### `.from(options)`




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:34`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L34)

---

## 🔨 Instance Methods

### `#signal()`

Returns the value of attribute signal


!!! success "Returns"

    **Type:** `Object`

    

    the current value of signal

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#current()`

Returns the value of attribute current


!!! success "Returns"

    **Type:** `Object`

    

    the current value of current

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#rows()`

Returns the value of attribute rows


!!! success "Returns"

    **Type:** `Object`

    

    the current value of rows

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#cols()`

Returns the value of attribute cols


!!! success "Returns"

    **Type:** `Object`

    

    the current value of cols

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#fee()`

Returns the value of attribute fee


!!! success "Returns"

    **Type:** `Object`

    

    the current value of fee

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#warmup()`

Returns the value of attribute warmup


!!! success "Returns"

    **Type:** `Object`

    

    the current value of warmup

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#valid()`

Returns the value of attribute valid


!!! success "Returns"

    **Type:** `Object`

    

    the current value of valid

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#name()`

Returns the value of attribute name


!!! success "Returns"

    **Type:** `Object`

    

    the current value of name

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#symbol()`

Returns the value of attribute symbol


!!! success "Returns"

    **Type:** `Object`

    

    the current value of symbol

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#mcpt_n()`

Returns the value of attribute mcpt_n


!!! success "Returns"

    **Type:** `Object`

    

    the current value of mcpt_n

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#seed()`

Returns the value of attribute seed


!!! success "Returns"

    **Type:** `Object`

    

    the current value of seed

??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L32)

---

### `#axes()`




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L39)

---

### `#labels()`

The fields that name what was evaluated.




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L42)

---

### `#lookahead(bars, warmup)`

Look-ahead check of the fixed-parameter signal.




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:45`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L45)

---

### `#permutation_test(test)`




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:47`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L47)

---

### `#fixed_signal()`

The signal with the evaluated parameter pair baked in.




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:50`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L50)

---

### `#scan_setup(axes)`

Scan settings; a nil warm-up becomes the longest integer window on the grid.




??? info "Source Location"
    [`lib/sqa/lab/evaluation.rb:53`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/evaluation.rb#L53)

---

## 📝 Attributes

### 👁️ `signal` <small>read-only</small>

Returns the value of attribute signal

### 👁️ `current` <small>read-only</small>

Returns the value of attribute current

### 👁️ `rows` <small>read-only</small>

Returns the value of attribute rows

### 👁️ `cols` <small>read-only</small>

Returns the value of attribute cols

### 👁️ `fee` <small>read-only</small>

Returns the value of attribute fee

### 👁️ `warmup` <small>read-only</small>

Returns the value of attribute warmup

### 👁️ `valid` <small>read-only</small>

Returns the value of attribute valid

### 👁️ `name` <small>read-only</small>

Returns the value of attribute name

### 👁️ `symbol` <small>read-only</small>

Returns the value of attribute symbol

### 👁️ `mcpt_n` <small>read-only</small>

Returns the value of attribute mcpt_n

### 👁️ `seed` <small>read-only</small>

Returns the value of attribute seed

