# 🔧 SQA::SeasonalAnalyzer

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/seasonal_analyzer.rb:18`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L18)

## 🏭 Class Methods

### `.analyze(stock)`

Analyze seasonal performance patterns

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stock` | `SQA::Stock` | Stock to analyze |
!!! success "Returns"

    **Type:** `Hash`

    

    Seasonal performance metadata

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L33)

---

### `.rankings(monthly_returns, quarterly_returns)`

Best and worst three months and two quarters by average return.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `monthly_returns` | `Hash` | Monthly return statistics |
    | `quarterly_returns` | `Hash` | Quarterly return statistics |
!!! success "Returns"

    **Type:** `Hash`

    

    { best_months:, worst_months:, best_quarters:, worst_quarters: }

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L49)

---

### `.dates_and_prices(df)`

Parsed dates and adjusted close prices of +df+ (the date column may be
named 'date' or 'timestamp').

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `df` | `SQA::DataFrame` |  |
!!! success "Returns"

    **Type:** `Array(Array<Date>, Array<Float>)`

    

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:67`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L67)

---

### `.filter_by_months(stock, months)`

Filter data by calendar months

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stock` | `SQA::Stock` | Stock to analyze |
    | `months` | `Array<Integer>` | Months to include (1-12) |
!!! success "Returns"

    **Type:** `Hash`

    

    Filtered data

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:80`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L80)

---

### `.filter_by_quarters(stock, quarters)`

Filter data by quarters

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stock` | `SQA::Stock` | Stock to analyze |
    | `quarters` | `Array<Integer>` | Quarters to include (1-4) |
!!! success "Returns"

    **Type:** `Hash`

    

    Filtered data

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:97`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L97)

---

### `.detect_seasonality?(monthly_returns)`

Detect if stock has seasonal pattern

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `monthly_returns` | `Hash` | Monthly return statistics |
!!! success "Returns"

    **Type:** `Boolean`

    

    True if significant seasonal pattern exists

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:114`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L114)

---

### `.std_dev(values)`

Population standard deviation of +values+.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `values` | `Array<Float>` |  |
!!! success "Returns"

    **Type:** `Float`

    

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:124`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L124)

---

### `.variance(values)`

Population variance of +values+.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `values` | `Array<Float>` |  |
!!! success "Returns"

    **Type:** `Float`

    

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:133`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L133)

---

### `.context_for_date(date)`

Get seasonal context for a specific date

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `date` | `Date` | Date to check |
!!! success "Returns"

    **Type:** `Hash`

    

    Seasonal context

??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:143`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L143)

---

### `.quarter_of(month)`

Calendar quarter (1-4) of a month (1-12).




??? info "Source Location"
    [`lib/sqa/seasonal_analyzer.rb:155`](https://github.com/madbomber/sqa/blob/main/lib/sqa/seasonal_analyzer.rb#L155)

---

## 📝 Attributes

