# 📦 SQA::DataFrame::Fmp

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/fmp.rb:31`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/fmp.rb#L31)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.recent(ticker, **window)`

Get recent daily data.

ticker    String  the security to retrieve
window    Hash    full: / from_date: (see FetchWindow); a compact
                  fetch covers the last COMPACT_DAYS days

Returns: SQA::DataFrame sorted ASCENDING (oldest to newest) for TA-Lib.




??? info "Source Location"
    [`lib/sqa/data_frame/daily_price_source.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/daily_price_source.rb#L55)

---

## 📝 Attributes

