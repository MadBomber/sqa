# 📦 SQA::Store::Importer

!!! note "Description"
    One-time migration of a legacy `data_dir` into the SQLite stores.
    
    The legacy layout was a single flat directory keyed only by ticker, which
    gave `<ticker>.json` two incompatible meanings: stock metadata written by
    {SQA::Stock}, and raw `{"summary", "chart"}` caches written by the Yahoo
    example scripts. This importer tells them apart by *schema* rather than
    by filename, moves the impostors aside, and leaves every original file
    where it found it.
    
    Nothing is deleted. Price CSVs and metadata JSON are copied into the
    stores; the source files remain readable until you choose to remove them.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/importer.rb:28`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L28)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.classify(document)`

Classifies a parsed JSON document without trusting its filename.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `document` | `Object` | Parsed JSON |
!!! success "Returns"

    **Type:** `Symbol`

    

    :metadata, :yahoo_cache, or :unknown

??? info "Source Location"
    [`lib/sqa/store/importer.rb:218`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L218)

---

### `.price_rows_from_csv(file)`

Reads a legacy price CSV into store-shaped rows, tolerating both the
current column names and the pre-migration ones (`open`, `high`,
`low`, `close`, `date`).

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `file` | `String, Pathname` |  |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    Empty if the file is unreadable or has no rows

??? info "Source Location"
    [`lib/sqa/store/importer.rb:232`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L232)

---

## 🔨 Instance Methods

### `#data_dir()`


!!! success "Returns"

    **Type:** `Pathname`

    

    The legacy data directory being read

??? info "Source Location"
    [`lib/sqa/store/importer.rb:64`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L64)

---

### `#initialize(data_dir:, market: = nil, portfolio: = nil, quarantine_dir: = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `data_dir` | `String, Pathname` | Legacy directory to import from |
    | `market` | `SQA::Store::Market` | Destination for stocks/prices/tickers |
    | `portfolio` | `SQA::Store::Portfolio` | Destination for portfolios |
    | `quarantine_dir` | `String, Pathname, nil` | Where impostor JSON goes;
defaults to `<data_dir>/#{QUARANTINE_DIRNAME}` |
!!! success "Returns"

    **Type:** `Importer`

    

    a new instance of Importer

??? info "Source Location"
    [`lib/sqa/store/importer.rb:88`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L88)

---

### `#market()`


!!! success "Returns"

    **Type:** `SQA::Store::Market`

    

??? info "Source Location"
    [`lib/sqa/store/importer.rb:98`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L98)

---

### `#portfolio()`


!!! success "Returns"

    **Type:** `SQA::Store::Portfolio`

    

??? info "Source Location"
    [`lib/sqa/store/importer.rb:101`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L101)

---

### `#run(dry_run: = false)`

Runs the import.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `dry_run` | `Boolean` | Report what would happen without writing |
!!! success "Returns"

    **Type:** `Report`

    

??? info "Source Location"
    [`lib/sqa/store/importer.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/importer.rb#L107)

---

## 📝 Attributes

### 👁️ `data_dir` <small>read-only</small>

