# 🔧 SQA::Store::Portfolio::Editing

!!! note "Description"
    Updating a portfolio's editable attributes.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:704`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L704)

## 🔨 Instance Methods

### `#update_portfolio(id, **attrs)`

Updates a portfolio's editable attributes.

Cash and positions are never edited here — they are consequences of the
trade history. Change them by recording trades.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` |  |
    | `attrs` | `Hash` | Any of :name, :kind, :description, :broker,
:currency, :commission, :opened_on, :closed_on |
!!! success "Returns"

    **Type:** `Hash`

    

    The updated portfolio row

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:716`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L716)

---

## 📝 Attributes

