# 📦 SQA::Store::Portfolio::KindChange

!!! note "Description"
    Turning a portfolio with buy/sell history into a watchlist.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:294`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L294)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#name()`

Returns the value of attribute name


!!! success "Returns"

    **Type:** `Object`

    

    the current value of name

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:294`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L294)

---

### `#from()`

Returns the value of attribute from


!!! success "Returns"

    **Type:** `Object`

    

    the current value of from

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:294`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L294)

---

### `#to()`

Returns the value of attribute to


!!! success "Returns"

    **Type:** `Object`

    

    the current value of to

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:294`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L294)

---

### `#into_watchlist?()`


!!! success "Returns"

    **Type:** `Boolean`

    

    true when the change makes a watchlist of another kind

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:298`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L298)

---

### `#refusal(id, traded)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` | the portfolio's id |
    | `traded` | `Integer` | its buy/sell trade count |
!!! success "Returns"

    **Type:** `String`

    

    why the change is refused, naming the alternative

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:303`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L303)

---

## 📝 Attributes

### 👁️ `name` <small>read-only</small>

Returns the value of attribute name

### 👁️ `from` <small>read-only</small>

Returns the value of attribute from

### 👁️ `to` <small>read-only</small>

Returns the value of attribute to

