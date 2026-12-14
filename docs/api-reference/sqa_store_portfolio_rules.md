# 🔧 SQA::Store::Portfolio::Rules

!!! note "Description"
    Pure validation messages: nil when the value is acceptable.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:344`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L344)

## 🏭 Class Methods

### `.kind_error(kind)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `kind` | `String, Symbol` |  |
!!! success "Returns"

    **Type:** `String, nil`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:349`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L349)

---

### `.action_error(action)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `action` | `String` |  |
!!! success "Returns"

    **Type:** `String, nil`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:355`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L355)

---

### `.edit_error(keys)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `keys` | `Array<Symbol, String>` | attributes to edit |
!!! success "Returns"

    **Type:** `String, nil`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:361`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L361)

---

### `.assignments(attrs)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `attrs` | `Hash` | editable attribute => value |
!!! success "Returns"

    **Type:** `Array(String, Array)`

    

    the SET clause and its values (dates ISO-8601)

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:368`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L368)

---

### `.export_problem(document)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `document` | `Object` | a parsed export |
!!! success "Returns"

    **Type:** `String, nil`

    

    what makes it unreadable

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:376`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L376)

---

## 📝 Attributes

