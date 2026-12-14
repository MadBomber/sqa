# 🔧 SQA::Store::Portfolio::Rows

!!! note "Description"
    Pure conversions between stored rows, {SQA::Portfolio} objects and
    {#record_trade} keywords.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:395`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L395)

## 🏭 Class Methods

### `.trade(row)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `Hash` | a trades row |
!!! success "Returns"

    **Type:** `Hash`

    

    record_trade keywords replaying it verbatim

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:403`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L403)

---

### `.opening(row, **extra)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `Hash` | a positions row |
    | `extra` | `Hash` | more record_trade keywords (commission:, note:) |
!!! success "Returns"

    **Type:** `Hash`

    

    record_trade keywords opening the same holding

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:408`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L408)

---

### `.imported_trades(document, plan)`

A watchlist import opens the exported positions; anything else
replays the exported trades verbatim.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `document` | `Hash` | a validated export |
    | `plan` | `NewPortfolio` | the portfolio being imported into |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    record_trade keywords

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:419`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L419)

---

### `.valuation(row)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `Hash` | a valuations row |
!!! success "Returns"

    **Type:** `Hash`

    

    record_valuation keywords

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:427`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L427)

---

### `.memory_trades(portfolio)`

A portfolio loaded from the legacy portfolio.csv has positions but no
trades, because that file never carried any. Those holdings become
`open` rows; otherwise the trade history is authoritative and
positions re-derive from it.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio` | `SQA::Portfolio` |  |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    record_trade keywords

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:436`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L436)

---

### `.memory_trade(trade)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `trade` | `SQA::Portfolio::Trade` |  |
!!! success "Returns"

    **Type:** `Hash`

    

    record_trade keywords

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:445`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L445)

---

### `.memory_position(position)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `position` | `SQA::Portfolio::Position` |  |
!!! success "Returns"

    **Type:** `Hash`

    

    record_trade keywords opening it

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:452`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L452)

---

### `.restore(record, position_rows, trade_rows)`

Positions and cash are restored directly rather than by replaying
trades through {SQA::Portfolio#buy}, so a real account whose history
predates its recorded cash still loads faithfully.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `record` | `Hash` | a portfolios row |
    | `position_rows` | `Array<Hash>` |  |
    | `trade_rows` | `Array<Hash>` |  |
!!! success "Returns"

    **Type:** `SQA::Portfolio`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:464`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L464)

---

### `.to_position(row)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `Hash` | a positions row |
!!! success "Returns"

    **Type:** `SQA::Portfolio::Position`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:474`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L474)

---

### `.to_trade(row)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `Hash` | a trades row |
!!! success "Returns"

    **Type:** `SQA::Portfolio::Trade`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:480`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L480)

---

## 📝 Attributes

