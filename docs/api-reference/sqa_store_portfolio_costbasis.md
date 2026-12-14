# 🔧 SQA::Store::Portfolio::CostBasis

!!! note "Description"
    Cost-basis arithmetic, extended onto Portfolio as its class methods.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:162`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L162)

## 🔨 Instance Methods

### `#increase(fill, held)`

Applies a buy or an open to a holding.

Pure: no database, no instance state. A first purchase establishes
the basis; a subsequent one averages into it.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fill` | `Fill` |  |
    | `held` | `Holding, nil` | Existing holding, if any |
!!! success "Returns"

    **Type:** `Holding`

    

    The resulting holding

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:171`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L171)

---

### `#decrease(fill, held)`

Applies a sale to a holding.

Pure, as {.increase} is.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fill` | `Fill` |  |
    | `held` | `Holding, nil` |  |
!!! success "Returns"

    **Type:** `Holding, nil`

    

    nil when the sale closes the position entirely

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:181`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L181)

---

## 📝 Attributes

