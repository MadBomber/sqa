# 🔧 SQA::DataFrame::Table::Construction

!!! note "Description"
    Builds a table's columns from CSV text, a Hash of columns or an Array
    of rows. Extended onto Table, so these are Table's class methods.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/table.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L33)

## 🔨 Instance Methods

### `#read_csv(source, types: = {})`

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

### `#csv_text(source)`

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

### `#cast_column(fields, type = nil)`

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

### `#cast(field, type = nil)`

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

### `#infer(text)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `text` | `String` | A non-empty, stripped field |
!!! success "Returns"

    **Type:** `Integer, Float, String`

    

??? info "Source Location"
    [`lib/sqa/data_frame/table.rb:70`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/table.rb#L70)

---

### `#columns_from(source)`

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

### `#columns_from_rows(rows)`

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

### `#pluck(rows, name)`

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

### `#validate_lengths(columns)`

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

## 📝 Attributes

