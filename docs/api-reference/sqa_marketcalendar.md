# 🔧 SQA::MarketCalendar

!!! note "Description"
    When a new daily bar can exist.
    
    US equity markets close at 4 pm New York time on weekdays; a daily bar is
    complete only after that close (plus a few minutes for data providers to
    publish it). SQA::Stock asks this module for the last completed session so
    it never asks a provider for a bar that cannot exist yet -- on weekends, in
    the evening, or before the close.
    
    Exchange holidays are not modeled: on a holiday this still expects that
    day's bar, and SQA::Stock's recheck interval (`price_recheck_minutes`)
    keeps the resulting check from repeating.
    
    Pure functions of the time given, so every rule can be tested without a
    clock.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/market_calendar.rb:21`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_calendar.rb#L21)

## 🏭 Class Methods

### `.last_completed_session(now = Time.now)`

The most recent weekday whose closing bar has been published.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `now` | `Time` | any zone; converted to New York time |
!!! success "Returns"

    **Type:** `Date`

    
!!! example "Usage Examples"

    ```ruby
    # Saturday afternoon: Friday's session
    SQA::MarketCalendar.last_completed_session(Time.utc(2026, 12, 12, 18))
    # => #<Date: 2026-12-11>
    ```
??? info "Source Location"
    [`lib/sqa/market_calendar.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_calendar.rb#L39)

---

### `.eastern(time)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `time` | `Time` |  |
!!! success "Returns"

    **Type:** `Time`

    

    the same instant in New York time

??? info "Source Location"
    [`lib/sqa/market_calendar.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_calendar.rb#L49)

---

### `.daylight_saving?(utc)`

US daylight saving time: from 2 am local on the second Sunday in March
to 2 am local on the first Sunday in November.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `utc` | `Time` | a UTC time |
!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/market_calendar.rb:59`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_calendar.rb#L59)

---

### `.nth_sunday(year, month, nth)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `year` | `Integer` |  |
    | `month` | `Integer` |  |
    | `nth` | `Integer` | 1 for the first Sunday, 2 for the second, ... |
!!! success "Returns"

    **Type:** `Integer`

    

    the day of the month

??? info "Source Location"
    [`lib/sqa/market_calendar.rb:70`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_calendar.rb#L70)

---

### `.weekday?(date)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `date` | `Date` |  |
!!! success "Returns"

    **Type:** `Boolean`

    

    Monday through Friday

??? info "Source Location"
    [`lib/sqa/market_calendar.rb:77`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_calendar.rb#L77)

---

### `.settled?(local)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `local` | `Time` | a New York time |
!!! success "Returns"

    **Type:** `Boolean`

    

    true once that day's closing bar is published

??? info "Source Location"
    [`lib/sqa/market_calendar.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/market_calendar.rb#L81)

---

## 📝 Attributes

