# 📦 RateLimitError

!!! note "Description"
    Raised when a data source refuses requests for being sent too many
    (HTTP 429), and while SQA is waiting out that source's cool-down.
    An ApiError, so SQA::Stock's fallback and cached-data paths catch it.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/errors.rb:85`](https://github.com/madbomber/sqa/blob/main/lib/sqa/errors.rb#L85)
    
    **Inherits from:** `ApiError`

## 🏭 Class Methods

### `.raise(why)`

Raises an ApiError with debug logging.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `why` | `String` | The error message from the API |


??? info "Source Location"
    [`lib/sqa/errors.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/errors.rb#L72)

---

## 📝 Attributes

