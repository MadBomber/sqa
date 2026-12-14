# 📦 AlphaVantageAPI

!!! note "Description"
    Alpha Vantage API wrapper
    Categories: Market Data, Technical Indicators, Trading, Economic Indicators, Digital/Forex
    See: https://www.alphavantage.co/documentation/
    
    Every endpoint method (AlphaVantageAPI#sma, #rsi, #time_series_daily, ...)
    is generated from the ENDPOINTS table below. Each takes keyword arguments
    only: the endpoint's required keywords must be given, its optional keywords
    fall back to their defaults, and any other keyword raises ArgumentError —
    the same contract a hand-written `def sma(symbol:, interval:, ...)` has.
    Method and parameter names mirror Alpha Vantage's literal API names.

!!! abstract "Source Information"
    **Defined in:** [`lib/api/alpha_vantage_api.rb:17`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L17)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#initialize(api_key)`


!!! success "Returns"

    **Type:** `AlphaVantageAPI`

    

    a new instance of AlphaVantageAPI

??? info "Source Location"
    [`lib/api/alpha_vantage_api.rb:162`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L162)

---

### `#query(function:, **params)`

Calls one Alpha Vantage function. Keyword arguments with nil values are
left out of the request.




??? info "Source Location"
    [`lib/api/alpha_vantage_api.rb:169`](https://github.com/madbomber/sqa/blob/main/lib/api/alpha_vantage_api.rb#L169)

---

## 📝 Attributes

