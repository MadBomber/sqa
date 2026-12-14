# 🔧 SQA::Stock::Conversions

!!! note "Description"
    Pure conversions of API payloads and arguments used by SQA::Stock.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/stock.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L51)

## 🏭 Class Methods

### `.source_symbol(source)`

Normalizes a data source and rejects one with no SQA::DataFrame adapter.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `Symbol, String` | The requested data source |
!!! success "Returns"

    **Type:** `Symbol`

    

    The source as a Symbol

??? info "Source Location"
    [`lib/sqa/stock.rb:59`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L59)

---

### `.typed_top(mash)`

Converts every entry of each TOP_COLLECTIONS list in +mash+ in place
(see .typed_top_entry).

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `mash` | `Hashie::Mash` | Parsed TOP_GAINERS_LOSERS response |
!!! success "Returns"

    **Type:** `Hashie::Mash`

    

    The same mash

??? info "Source Location"
    [`lib/sqa/stock.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L72)

---

### `.typed_top_entry(entry, keys)`

Converts one top-movers entry in place: 'ticker' stays a String,
'volume' becomes an Integer and every other field a Float.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `entry` | `Hashie::Mash` |  |
    | `keys` | `Array<String>` | Field names to convert |
!!! success "Returns"

    **Type:** `Array<String>`

    

    keys

??? info "Source Location"
    [`lib/sqa/stock.rb:85`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L85)

---

### `.normalize_overview(raw)`

Snake-cases the keys of an OVERVIEW response; OVERVIEW_STRING_FIELDS
keep their String values, every other value becomes a Float.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `raw` | `Hash` |  |
!!! success "Returns"

    **Type:** `Hash`

    

??? info "Source Location"
    [`lib/sqa/stock.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stock.rb#L98)

---

## 📝 Attributes

