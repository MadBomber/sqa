# 📦 SQA::Lab::Paper::Guard

!!! note "Description"
    Global kill switch. The HALT file's existence is what counts; its JSON
    body is attribution only, so a truncated or corrupt file still halts.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/paper.rb:58`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L58)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#directory()`

Returns the value of attribute directory.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L61)

---

### `#audit()`

Returns the value of attribute audit.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:61`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L61)

---

### `#initialize(directory, audit: = Audit.new(File.join(directory, 'audit.jsonl')))`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `directory` | `String` | where the HALT file lives |
    | `audit` | `Audit` | defaults to audit.jsonl in `directory` |
!!! success "Returns"

    **Type:** `Guard`

    

    a new instance of Guard

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:65`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L65)

---

### `#halt_path()`




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:71`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L71)

---

### `#halted?()`

In-memory flag first: a full disk must not be able to un-halt us.


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:74`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L74)

---

### `#trip(reason:, source: = 'unknown')`

Stop all trading. Always allowed, for anyone.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:77`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L77)

---

### `#clear(confirmed_by:)`

Resume trading. A human decision: it must be attributed to a person.




??? info "Source Location"
    [`lib/sqa/lab/paper.rb:89`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L89)

---

### `#reason()`


!!! success "Returns"

    **Type:** `Hash, nil`

    

    who halted and why, when that can be read

??? info "Source Location"
    [`lib/sqa/lab/paper.rb:99`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L99)

---

## 📝 Attributes

### 👁️ `directory` <small>read-only</small>

Returns the value of attribute directory.

### 👁️ `audit` <small>read-only</small>

Returns the value of attribute audit.

