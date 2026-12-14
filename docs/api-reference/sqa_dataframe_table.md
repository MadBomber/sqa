# 📦 SQA::DataFrame::Table

!!! note "Description"
    The columnar table behind {SQA::DataFrame}: named, equal-length columns of
    plain Ruby values. Pure Ruby, no native extension.
    
    A Table is immutable. Every operation that changes the data returns a new
    Table, so one can be handed around (stock.df.data) without defensive copies.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/table.rb:20`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L20)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.read_csv(source, types: = {})`

Parses CSV text (first row is the header) into a Table.

Without an explicit type a field becomes an Integer or Float when it
looks like one and stays a String otherwise. An empty field is nil.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `String, Pathname, IO` | A path, or anything that responds to #read |
    | `types` | `Hash{String => Class}` | Column name => Float, Integer or String |
!!! success "Returns"

    **Type:** `Table`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L42)

---

### `.csv_text(source)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `String, Pathname, IO` | A path, or anything that responds to #read |
!!! success "Returns"

    **Type:** `String`

    

    the CSV text

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:50`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L50)

---

### `.cast_column(fields, type = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fields` | `Array<String, nil>` | One column's raw CSV fields |
    | `type` | `Class, nil` | Explicit type, or nil to infer one per field |
!!! success "Returns"

    **Type:** `Array`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L55)

---

### `.cast(field, type = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `field` | `String, nil` | Raw CSV field |
    | `type` | `Class, nil` | Explicit type, or nil to infer one |
!!! success "Returns"

    **Type:** `Object`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L60)

---

### `.infer(text)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `text` | `String` | A non-empty, stripped field |
!!! success "Returns"

    **Type:** `Integer, Float, String`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:70`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L70)

---

### `.columns_from(source)`

Normalizes any accepted input into a Hash of column name => values.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `Table, Hash, Array<Hash>, nil` |  |
!!! success "Returns"

    **Type:** `Hash{String => Array}`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:83`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L83)

---

### `.columns_from_rows(rows)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `rows` | `Array<Hash>` | One hash per row |
!!! success "Returns"

    **Type:** `Hash{String => Array}`

    

    Columns in first-seen order; a key a row lacks is nil

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L98)

---

### `.pluck(rows, name)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `rows` | `Array<Hash>` |  |
    | `name` | `String` |  |
!!! success "Returns"

    **Type:** `Array`

    

    Each row's value for `name` (nil where a row lacks it)

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:109`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L109)

---

### `.validate_lengths(columns)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `columns` | `Hash{String => Array}` |  |
!!! success "Returns"

    **Type:** `Hash{String => Array}`

    

    The same hash

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:114`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L114)

---

## 🔨 Instance Methods

### `#initialize(source = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `Table, Hash{String, Symbol => Array}, Array<Hash>, nil` | Columns as a hash of arrays, rows as an array of hashes, or nothing |
!!! success "Returns"

    **Type:** `Table`

    

    a new instance of Table

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:125`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L125)

---

### `#columns()`


!!! success "Returns"

    **Type:** `Array<String>`

    

    Column names, in order

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:130`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L130)

---

### `#height()`


!!! success "Returns"

    **Type:** `Integer`

    

    Number of rows

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:133`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L133)

---

### `#width()`


!!! success "Returns"

    **Type:** `Integer`

    

    Number of columns

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:136`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L136)

---

### `#shape()`


!!! success "Returns"

    **Type:** `Array(Integer, Integer)`

    

    [rows, columns]

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:139`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L139)

---

### `#empty?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:142`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L142)

---

### `#[](name)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `name` | `String, Symbol` |  |
!!! success "Returns"

    **Type:** `Series`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:147`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L147)

---

### `#to_h()`


!!! success "Returns"

    **Type:** `Hash{String => Array}`

    

    Column name => a copy of its values

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:153`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L153)

---

### `#rows(named: = false)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `named` | `Boolean` | Hashes keyed by column name (true) or bare arrays (false) |
!!! success "Returns"

    **Type:** `Array<Hash{String => Object}>, Array<Array>`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:157`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L157)

---

### `#with_columns(*series)`

Adds columns, or replaces the ones that share a name.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `series` | `Array<Series>` |  |
!!! success "Returns"

    **Type:** `Table`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:167`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L167)

---

### `#rename(mapping)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `mapping` | `Hash{String, Symbol => String, Symbol}` | Old name => new name |
!!! success "Returns"

    **Type:** `Table`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:173`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L173)

---

### `#vstack(other)`

Stacks another table's rows beneath this one's.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `other` | `Table` |  |
!!! success "Returns"

    **Type:** `Table`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:183`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L183)

---

### `#filter()`

Keeps the rows for which the block is true.


!!! success "Returns"

    **Type:** `Table`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:195`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L195)

---

### `#unique(subset: = nil, keep: = 'first')`

Drops rows that repeat an earlier (or later) row's values in `subset`.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `subset` | `Array<String>, String, nil` | Columns that define a duplicate (default, or empty: all) |
    | `keep` | `String, Symbol` | "first" or "last" occurrence |
!!! success "Returns"

    **Type:** `Table`

    

    Rows in their original order

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:202`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L202)

---

### `#sort(by, descending: = false)`

Orders the rows by one column. The sort is stable and nils sort last.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `by` | `String, Symbol` | Column to sort on |
    | `descending` | `Boolean` |  |
!!! success "Returns"

    **Type:** `Table`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:216`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L216)

---

### `#head(count = 5)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `count` | `Integer` |  |
!!! success "Returns"

    **Type:** `Table`

    

    The first `count` rows

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:226`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L226)

---

### `#tail(count = 5)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `count` | `Integer` |  |
!!! success "Returns"

    **Type:** `Table`

    

    The last `count` rows

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:230`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L230)

---

### `#write_csv(path)`

Writes the table as CSV with a header row.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `path` | `String, Pathname` |  |
!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:236`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L236)

---

### `#==(other)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `other` | `Object` |  |
!!! success "Returns"

    **Type:** `Boolean`

    

    true for a table with the same columns, in order, and values

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:242`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L242)

---

### `#inspect()`


!!! success "Returns"

    **Type:** `String`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:245`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L245)

---

## 📝 Attributes

