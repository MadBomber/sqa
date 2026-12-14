# 📦 SQA::DataFrame::AlphaVantage

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/alpha_vantage.rb:9`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/alpha_vantage.rb#L9)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.recent(ticker, **window)`

Get recent data from Alpha Vantage API

ticker String the security to retrieve
window Hash   full: (full history rather than compact, the last 100
              days) / from_date: (fetch data after this date, for
              incremental updates); see FetchWindow

Returns: SQA::DataFrame sorted in ASCENDING order (oldest to newest)
Note: Alpha Vantage returns data newest-first, but we sort ascending for TA-Lib compatibility.
Alpha Vantage doesn't split close/adjusted_close, so adj_close_price is a copy of close_price.




??? info "Source Location"
    [`lib/sqa/data_frame/alpha_vantage.rb:45`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/alpha_vantage.rb#L45)

---

## 📝 Attributes

