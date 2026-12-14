# 📦 SQA::GeneticProgram

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/gp.rb:37`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L37)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#stock()`

Returns the value of attribute stock.




??? info "Source Location"
    [`lib/sqa/gp.rb:68`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L68)

---

### `#population()`

Returns the value of attribute population.




??? info "Source Location"
    [`lib/sqa/gp.rb:68`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L68)

---

### `#best_individual()`

Returns the value of attribute best_individual.




??? info "Source Location"
    [`lib/sqa/gp.rb:68`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L68)

---

### `#generation()`

Returns the value of attribute generation.




??? info "Source Location"
    [`lib/sqa/gp.rb:68`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L68)

---

### `#history()`

Returns the value of attribute history.




??? info "Source Location"
    [`lib/sqa/gp.rb:68`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L68)

---

### `#initialize(stock:, population_size: = 50, generations: = 100, mutation_rate: = 0.15, crossover_rate: = 0.7, elitism_count: = 2)`


!!! success "Returns"

    **Type:** `GeneticProgram`

    

    a new instance of GeneticProgram

??? info "Source Location"
    [`lib/sqa/gp.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L81)

---

### `#define_genes(**constraints)`

Define the parameter space for evolution

Example:
  gp.define_genes(
    indicator: [:rsi, :macd, :stoch],
    period: (5..30).to_a,
    buy_threshold: (20..40).to_a,
    sell_threshold: (60..80).to_a
  )




??? info "Source Location"
    [`lib/sqa/gp.rb:102`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L102)

---

### `#fitness(&block)`

Define how to evaluate fitness for an individual

The block receives an individual's genes hash and should return
a numeric fitness value (higher is better)

Example:
  gp.fitness do |genes|
    backtest = SQA::Backtest.new(
      stock: stock,
      strategy: create_strategy_from_genes(genes),
      initial_capital: 10_000
    )
    results = backtest.run
    results.total_return # Higher return = higher fitness
  end




??? info "Source Location"
    [`lib/sqa/gp.rb:122`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L122)

---

### `#evolve()`

Run the genetic algorithm evolution




??? info "Source Location"
    [`lib/sqa/gp.rb:128`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L128)

---

## 📝 Attributes

### 👁️ `stock` <small>read-only</small>

Returns the value of attribute stock.

### 👁️ `population` <small>read-only</small>

Returns the value of attribute population.

### 👁️ `best_individual` <small>read-only</small>

Returns the value of attribute best_individual.

### 👁️ `generation` <small>read-only</small>

Returns the value of attribute generation.

### 👁️ `history` <small>read-only</small>

Returns the value of attribute history.

