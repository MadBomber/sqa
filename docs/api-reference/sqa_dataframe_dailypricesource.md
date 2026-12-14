# 🔧 SQA::DataFrame::DailyPriceSource

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/daily_price_source.rb:47`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L47)

## 🏭 Class Methods

### `.finish(sqa_df, window)`

Trims a fetched frame to the window, adds adj_close_price as a copy of
close_price (these sources have no adjusted close, and strategies
expect the column) and sorts it ascending (oldest first) for TA-Lib.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `sqa_df` | `SQA::DataFrame` | as fetched |
    | `window` | `FetchWindow` |  |
!!! success "Returns"

    **Type:** `SQA::DataFrame`

    

    sqa_df, its data replaced

??? info "Source Location"
    [`lib/sqa/data_frame/daily_price_source.rb:69`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L69)

---

## 🔨 Instance Methods

### `#recent(ticker, **window)`

Get recent daily data.

ticker    String  the security to retrieve
window    Hash    full: / from_date: (see FetchWindow); a compact
                  fetch covers the last COMPACT_DAYS days

Returns: SQA::DataFrame sorted ASCENDING (oldest to newest) for TA-Lib.




??? info "Source Location"
    [`lib/sqa/data_frame/daily_price_source.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L55)

---

## 📝 Attributes

