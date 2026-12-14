# 📦 SQA::Store::StockDocuments

!!! note "Description"
    The JSON document columns of a stocks row, in column order. Both are
    optional; a nil document is stored as {}. Unknown keywords raise
    ArgumentError, so save_stock keeps its keyword contract.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/market.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L12)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#overview()`

Returns the value of attribute overview


!!! success "Returns"

    **Type:** `Object`

    

    the current value of overview

??? info "Source Location"
    [`lib/sqa/store/market.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L12)

---

### `#indicators()`

Returns the value of attribute indicators


!!! success "Returns"

    **Type:** `Object`

    

    the current value of indicators

??? info "Source Location"
    [`lib/sqa/store/market.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L12)

---

### `#initialize(overview: = nil, indicators: = nil)`


!!! success "Returns"

    **Type:** `StockDocuments`

    

    a new instance of StockDocuments

??? info "Source Location"
    [`lib/sqa/store/market.rb:13`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L13)

---

### `#json_columns()`


!!! success "Returns"

    **Type:** `Array<String>`

    

    each document JSON-encoded, in column order

??? info "Source Location"
    [`lib/sqa/store/market.rb:16`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/market.rb#L16)

---

## 📝 Attributes

### 👁️ `overview` <small>read-only</small>

Returns the value of attribute overview

### 👁️ `indicators` <small>read-only</small>

Returns the value of attribute indicators

