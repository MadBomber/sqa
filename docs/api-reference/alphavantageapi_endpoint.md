# 📦 AlphaVantageAPI::Endpoint

!!! note "Description"
    One Alpha Vantage function: its API name, required keywords and optional
    keywords with their default values.

!!! abstract "Source Information"
    **Defined in:** [`lib/api/alpha_vantage_api.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L22)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#function()`

Returns the value of attribute function


!!! success "Returns"

    **Type:** `Object`

    

    the current value of function

??? info "Source Location"
    [`lib/api/alpha_vantage_api.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L22)

---

### `#required()`

Returns the value of attribute required


!!! success "Returns"

    **Type:** `Object`

    

    the current value of required

??? info "Source Location"
    [`lib/api/alpha_vantage_api.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L22)

---

### `#optional()`

Returns the value of attribute optional


!!! success "Returns"

    **Type:** `Object`

    

    the current value of optional

??? info "Source Location"
    [`lib/api/alpha_vantage_api.rb:22`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L22)

---

### `#initialize(function:, required: = [], optional: = {})`


!!! success "Returns"

    **Type:** `Endpoint`

    

    a new instance of Endpoint

??? info "Source Location"
    [`lib/api/alpha_vantage_api.rb:23`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L23)

---

### `#arguments(given)`

Validates the caller's keywords and returns the full query keywords
(optional defaults merged under the given values).




??? info "Source Location"
    [`lib/api/alpha_vantage_api.rb:29`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L29)

---

## 📝 Attributes

### 👁️ `function` <small>read-only</small>

Returns the value of attribute function

### 👁️ `required` <small>read-only</small>

Returns the value of attribute required

### 👁️ `optional` <small>read-only</small>

Returns the value of attribute optional

