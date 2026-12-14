# 📦 SQA::DataFrame::Series

!!! note "Description"
    One named column of a {Table}: an immutable, ordered list of values.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/series.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L12)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#name()`


!!! success "Returns"

    **Type:** `String`

    

    Column name

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:16`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L16)

---

### `#initialize(name, values)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `name` | `String, Symbol` | Column name |
    | `values` | `Array` | Column values, in row order |
!!! success "Returns"

    **Type:** `Series`

    

    a new instance of Series

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:20`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L20)

---

### `#to_a()`


!!! success "Returns"

    **Type:** `Array`

    

    A copy of the values the caller is free to modify

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:26`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L26)

---

### `#each()`


!!! success "Returns"

    **Type:** `Enumerator, self`

    

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:30`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L30)

---

### `#size()`


!!! success "Returns"

    **Type:** `Integer`

    

    Number of values

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:38`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L38)

---

### `#length()`


!!! success "Returns"

    **Type:** `Integer`

    

    Number of values

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L39)

---

### `#empty?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L42)

---

### `#[](index)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `index` | `Integer, Range` |  |
!!! success "Returns"

    **Type:** `Object, Array`

    

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:46`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L46)

---

### `#last(count = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `count` | `Integer, nil` |  |
!!! success "Returns"

    **Type:** `Object, Array`

    

    Last value, or the last `count` values

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:50`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L50)

---

### `#alias(new_name)`

The same values under a different column name.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `new_name` | `String, Symbol` |  |
!!! success "Returns"

    **Type:** `Series`

    

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:56`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L56)

---

### `#map_elements()`

A same-named series holding the result of the block for every value.
Nils stay nil without reaching the block.


!!! success "Returns"

    **Type:** `Series`

    

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:63`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L63)

---

### `#mean()`


!!! success "Returns"

    **Type:** `Float, nil`

    

    Arithmetic mean of the non-nil values

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:66`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L66)

---

### `#==(other)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `other` | `Object` |  |
!!! success "Returns"

    **Type:** `Boolean`

    

    true for a series with the same name and values

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:73`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L73)

---

### `#inspect()`


!!! success "Returns"

    **Type:** `String`

    

??? info "Source Location"
    [`lib/sqa/data_frame/series.rb:76`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/series.rb#L76)

---

## 📝 Attributes

### 👁️ `name` <small>read-only</small>

