# 📦 SQA::StrategyGenerator::WalkForward

!!! note "Description"
    Walk-forward validation: discover on a rolling training window, then
    backtest each discovered pattern on the following test window.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:680`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L680)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.metrics(results)`

Backtest metrics recorded for each validated pattern




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:729`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L729)

---

### `.validated?(results)`

A pattern is kept when it made money with a decent Sharpe ratio


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:738`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L738)

---

## 🔨 Instance Methods

### `#initialize(stock:, settings:, train_size:, test_size:, step_size:)`


!!! success "Returns"

    **Type:** `WalkForward`

    

    a new instance of WalkForward

??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:707`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L707)

---

### `#run()`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:717`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L717)

---

## 📝 Attributes

