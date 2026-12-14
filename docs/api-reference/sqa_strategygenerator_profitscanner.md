# 📦 SQA::StrategyGenerator::ProfitScanner

!!! note "Description"
    Scans inflection points, applies the FPL filters and collects a
    ProfitablePoint for each one that clears the gain/loss threshold.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:262`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L262)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.percent_change(from, to)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:278`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L278)

---

### `.fpl_quality_report(points)`

Average FPL risk/magnitude and direction distribution of the points,
or nil when they carry no FPL data




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:284`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L284)

---

### `.average(values)`

Sum of the non-nil values over all values (nil included), rounded
to 2 places




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:296`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L296)

---

## 🔨 Instance Methods

### `#points()`

Returns the value of attribute points.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:263`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L263)

---

### `#filter_counts()`

Returns the value of attribute filter_counts.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:263`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L263)

---

### `#initialize(prices, fpl_analysis, settings)`


!!! success "Returns"

    **Type:** `ProfitScanner`

    

    a new instance of ProfitScanner

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:265`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L265)

---

### `#scan(inflection_points)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:273`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L273)

---

## 📝 Attributes

### 👁️ `points` <small>read-only</small>

Returns the value of attribute points.

### 👁️ `filter_counts` <small>read-only</small>

Returns the value of attribute filter_counts.

