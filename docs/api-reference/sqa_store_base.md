# 📦 SQA::Store::Base

!!! note "Description"
    Shared connection handling and schema migration for SQA's SQLite stores.
    
    Subclasses supply an ordered list of DDL batches via {#migrations}. The
    index of a batch plus one is the schema version it establishes, recorded
    in SQLite's `user_version` pragma. Migrations are therefore append-only:
    editing or reordering an already-released batch would leave existing
    databases on a version whose schema no longer matches.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/base.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L22)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.iso_date(value)`

Normalizes a Date, Time, or parseable String to an ISO-8601 date string.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Date, Time, String, nil` |  |
!!! success "Returns"

    **Type:** `String, nil`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:79`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L79)

---

### `.now()`


!!! success "Returns"

    **Type:** `String`

    

    Current UTC timestamp, ISO-8601

??? info "Source Location"
    [`lib/sqa/store/base.rb:89`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L89)

---

## 🔨 Instance Methods

### `#path()`


!!! success "Returns"

    **Type:** `Pathname`

    

    Absolute path to the SQLite database file

??? info "Source Location"
    [`lib/sqa/store/base.rb:24`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L24)

---

### `#db()`


!!! success "Returns"

    **Type:** `SQLite3::Database`

    

    The open connection

??? info "Source Location"
    [`lib/sqa/store/base.rb:27`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L27)

---

### `#initialize(path)`

Opens (creating if necessary) the database and brings its schema up to
date.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `path` | `String, Pathname` | Path to the SQLite file |
!!! success "Returns"

    **Type:** `Base`

    

    a new instance of Base

??? info "Source Location"
    [`lib/sqa/store/base.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L33)

---

### `#migrations()`

Ordered DDL batches, oldest first. Index + 1 is the resulting schema
version.


!!! success "Returns"

    **Type:** `Array<String>`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:47`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L47)

---

### `#schema_version()`


!!! success "Returns"

    **Type:** `Integer`

    

    The schema version currently recorded in the file

??? info "Source Location"
    [`lib/sqa/store/base.rb:52`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L52)

---

### `#closed?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L55)

---

### `#close()`

Closes the connection. Safe to call more than once.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L60)

---

### `#transaction()`

Runs a block inside a transaction, joining an outer transaction rather
than nesting (SQLite has no nested transactions).


!!! success "Returns"

    **Type:** `Object`

    

    the block's value

??? info "Source Location"
    [`lib/sqa/store/base.rb:69`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L69)

---

## 📝 Attributes

### 👁️ `path` <small>read-only</small>

### 👁️ `db` <small>read-only</small>

