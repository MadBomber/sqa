# 🔧 SQA::Store::Importer::Legacy

!!! note "Description"
    Pure readers for the legacy file formats: no store access, no state.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/importer.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L120)

## 🏭 Class Methods

### `.read_json(file)`

Parses a legacy JSON file.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `file` | `Pathname` |  |
!!! success "Returns"

    **Type:** `Object`

    

    the parsed document, or UNPARSEABLE

??? info "Source Location"
    [`lib/sqa/store/importer.rb:127`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L127)

---

### `.stock_attributes(document)`

The save_stock keywords (besides ticker:) for a legacy metadata document.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `document` | `Hash` | parsed `<ticker>.json` |
!!! success "Returns"

    **Type:** `Hash`

    

??? info "Source Location"
    [`lib/sqa/store/importer.rb:137`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L137)

---

### `.position(row)`

The record_trade keywords (besides portfolio_id:) for one
portfolio.csv row, imported as an `open` position.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `CSV::Row, Hash` |  |
!!! success "Returns"

    **Type:** `Hash, nil`

    

    nil when shares or avg_cost is not positive

??? info "Source Location"
    [`lib/sqa/store/importer.rb:152`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L152)

---

### `.trade(row)`

The record_trade keywords (besides portfolio_id:) for one trades.csv row.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `row` | `CSV::Row, Hash` |  |
!!! success "Returns"

    **Type:** `Hash, nil`

    

    nil when shares or price is not positive

??? info "Source Location"
    [`lib/sqa/store/importer.rb:164`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L164)

---

### `.skipped_trade_note(file, row, error)`


!!! success "Returns"

    **Type:** `String`

    

    the report line for a trades.csv row the store refused

??? info "Source Location"
    [`lib/sqa/store/importer.rb:174`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L174)

---

### `.csv_price_row(hash)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `hash` | `Hash` | one CSV row |
!!! success "Returns"

    **Type:** `Hash, nil`

    

    store-shaped row, or nil for a blank/undated row

??? info "Source Location"
    [`lib/sqa/store/importer.rb:180`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L180)

---

### `.blank_row?(hash)`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/store/importer.rb:189`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L189)

---

### `.price_row(hash, stamp)`

A missing adjusted close falls back to the close.




??? info "Source Location"
    [`lib/sqa/store/importer.rb:201`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L201)

---

### `.numeric(value)`




??? info "Source Location"
    [`lib/sqa/store/importer.rb:208`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L208)

---

### `.volume(value)`




??? info "Source Location"
    [`lib/sqa/store/importer.rb:210`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L210)

---

## 📝 Attributes

