# 📦 SQA::StrategyGenerator::StrategyBuilder

!!! note "Description"
    Builds executable strategies (Proc, Class or KBS) from a pattern

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:578`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L578)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.strategy_class(trade, conditions)`

Anonymous strategy class whose .trade is the given lambda and whose
.pattern returns the conditions




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:613`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L613)

---

## 🔨 Instance Methods

### `#initialize(indicators_config)`


!!! success "Returns"

    **Type:** `StrategyBuilder`

    

    a new instance of StrategyBuilder

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:586`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L586)

---

### `#build(pattern, strategy_type)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:590`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L590)

---

### `#matches?(conditions, vector)`

True when every condition's expected state matches the vector


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:601`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L601)

---

### `#indicator_state(vector, indicator)`

Current state of one indicator in a vector, :unknown if unsupported




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:606`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L606)

---

## 📝 Attributes

