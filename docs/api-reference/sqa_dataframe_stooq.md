# 📦 SQA::DataFrame::Stooq

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/data_frame/stooq.rb:24`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/stooq.rb#L24)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.stooq_symbol(ticker)`

Translate an SQA/Yahoo-style ticker into the market-qualified symbol
STOOQ expects. US equities need a ".us" suffix; index symbols ("^spx")
and symbols already carrying an exchange suffix ("vod.uk") pass through.

ticker String e.g. "AAPL", "^SPX", "VOD.UK"
Returns String the STOOQ symbol, downcased (e.g. "aapl.us")




??? info "Source Location"
    [`lib/sqa/data_frame/stooq.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/data_frame/stooq.rb#L120)

---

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

