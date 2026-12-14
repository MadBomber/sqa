# 📦 SQA::Lab::Paper::Audit

!!! note "Description"
    Append-only audit log: one JSON object per line, flushed to disk.
    Recording never raises -- a failed log line must not mask the real error.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/paper.rb:28`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L28)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#path()`

Returns the value of attribute path.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:29`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L29)

---

### `#initialize(path)`


!!! success "Returns"

    **Type:** `Audit`

    

    a new instance of Audit

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:31`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L31)

---

### `#record(event, **fields)`


!!! success "Returns"

    **Type:** `Hash`

    

    the entry that was (or could not be) written

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:36`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L36)

---

### `#entries()`


!!! success "Returns"

    **Type:** `Array<Hash>`

    

    every entry, oldest first

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L49)

---

## 📝 Attributes

### 👁️ `path` <small>read-only</small>

Returns the value of attribute path.

