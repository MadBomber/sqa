# 📦 SQA::FMP

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/fmp.rb:24`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fmp.rb#L24)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.overview(ticker, **sections)`

Build a company fundamentals Hash for `ticker`, ready to merge into
SQA::Stock#overview.

ticker   String  the security (e.g. "AAPL")
sections Hash    include_executives: fetch the key-executives list
                 (1 extra call; default true) and include_dividends:
                 fetch the dividend history (1 extra call; default true)

Returns: Hash with snake_case scalar keys (name, sector, industry,
         pe_ratio, market_capitalization, ceo, ...) plus "executives"
         and "dividends" arrays when requested.




??? info "Source Location"
    [`lib/sqa/fmp.rb:82`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fmp.rb#L82)

---

### `.profile(ticker)`

GET /stable/profile -- company profile (name, sector, industry, ceo,
beta, description, exchange, ...). Returns the first (only) record Hash,
or {} if FMP returns no rows (unknown symbol).




??? info "Source Location"
    [`lib/sqa/fmp.rb:105`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fmp.rb#L105)

---

### `.ratios(ticker)`

GET /stable/ratios-ttm -- trailing-twelve-month valuation ratios, mined
here for P/E (priceToEarningsRatioTTM), TTM EPS (netIncomePerShareTTM),
price/book and price/sales. Returns the first record Hash or {}.




??? info "Source Location"
    [`lib/sqa/fmp.rb:112`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fmp.rb#L112)

---

### `.executives(ticker)`

GET /stable/key-executives -- array of {title, name, pay, currencyPay,
gender, yearBorn, ...}, snake_cased. This is the field Alpha Vantage and
free Finnhub don't provide.




??? info "Source Location"
    [`lib/sqa/fmp.rb:119`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fmp.rb#L119)

---

### `.dividends(ticker)`

GET /stable/dividends -- dividend payment history, newest-first from FMP;
returned oldest-first here to match SQA's ascending (TA-Lib) convention.
Each entry: {date, record_date, payment_date, declaration_date,
dividend, adj_dividend, yield, frequency}.




??? info "Source Location"
    [`lib/sqa/fmp.rb:128`](https://github.com/madbomber/sqa/blob/main/lib/sqa/fmp.rb#L128)

---

## 📝 Attributes

