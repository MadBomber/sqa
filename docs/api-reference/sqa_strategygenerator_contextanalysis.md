# 📦 SQA::StrategyGenerator::ContextAnalysis

!!! note "Description"
    Detects market regime and seasonality for a stock and tags patterns
    with that context (plus sector and discovery period).

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:831`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L831)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.total_days(periods)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:855`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L855)

---

### `.summary(patterns)`

Console summary of a context-aware discovery run




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:860`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L860)

---

### `.seasonal_report(seasonal_data)`

Console report of SQA::SeasonalAnalyzer.analyze output




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:872`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L872)

---

## 🔨 Instance Methods

### `#initialize(stock, regime:, seasonal:, sector:)`


!!! success "Returns"

    **Type:** `ContextAnalysis`

    

    a new instance of ContextAnalysis

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:832`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L832)

---

### `#analyze()`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:841`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L841)

---

### `#tag_all(patterns)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:847`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L847)

---

## 📝 Attributes

