# 🔧 SQA::PatternMatcher::ChartPatterns

!!! note "Description"
    Chart-pattern recognition over a price series and its extrema
    (each extremum is a Hash with :index and :price).

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/pattern_matcher.rb:467`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L467)

## 🏭 Class Methods

### `.double_tops(prices, peaks)`

Every double top formed by consecutive peaks




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:476`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L476)

---

### `.double_bottoms(prices, valleys)`

Every double bottom formed by consecutive valleys




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:483`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L483)

---

### `.double_top(prices, first, second)`

A double-top Hash for two peaks, or nil when they don't form one




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:490`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L490)

---

### `.double_bottom(prices, first, second)`

A double-bottom Hash for two valleys, or nil when they don't form one




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:508`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L508)

---

### `.twins?(first, second)`

Two extrema close enough in time and similar enough in price


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:526`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L526)

---

### `.head_and_shoulders(peaks)`

Every head-and-shoulders formed by three consecutive peaks




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:536`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L536)

---

### `.head_and_shoulders_at(left, head, right)`

A head-and-shoulders Hash for three peaks, or nil




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:543`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L543)

---

### `.converging_triangle(peaks, valleys)`

The triangle pattern result if peaks are trending down and valleys
are trending up (converging), otherwise no patterns.




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:561`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L561)

---

### `.slope(points)`

Slope of price change between the first and last extrema points




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:573`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L573)

---

### `.extrema(series, comparator)`

Local extrema of a series. A point is an extremum when it satisfies
`comparator` (:>= for peaks, :<= for valleys) against every price
within WINDOW on both sides.




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:584`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L584)

---

### `.extremum_at(series, idx, comparator)`

The extremum Hash at idx, or nil when idx is not an extremum




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:591`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L591)

---

## 📝 Attributes

