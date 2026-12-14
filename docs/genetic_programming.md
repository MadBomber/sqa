### Overview of Genetic Programming (GP)

Genetic Programming (GP) is an evolutionary algorithm-inspired methodology used to evolve programs or models, particularly to solve optimization and search problems. GP simulates the process of natural selection by treating potential solutions as members of a population of programs. These programs are encoded as trees, where the nodes represent operations or functions and the leaves represent input data. During the GP process, populations evolve over generations using genetic operations such as mutation, crossover (recombination), and selection according to their fitness.

#### definitions
##### Single Signal with Varying Parameters

prices: historical price data for a stock (Array of Hash)
pww: past window width (Integer)
fww: future window width (Integer)
gain: (Float)
loss: (Float)
indicator: historical signal values (Float)
signal: buy/sell/hold (Symbol)
x: today - instance in time (Integer)

Different fitness functions for buy/sell/hold

pwi = (x-pww .. x)
fwi = (x+1 .. x+fww)

signal  = signal_function(prices, x, pww)
gain    = prices[fwi].max - prices[x] # could be negative
loss    = prices[fwi].min - prices[x]
delta   = decision-point amount (Float)
          buy when  forecast_price - prices[x] >= delta
            buy to realize gain
          
          sell when prices[x] - forecast_price >= delta
            sell to avoid loss

fitness_sell = gain - delta # more positive the better
fitness_buy  = loss + delta # more negative the better
fitness_hold = gain.abs < delta && loss.abs < delta

Want to mutate pww, fww -- maybe x? to see if solution holds

##### Multiple Signals with varying parameters

TBD

### How GP Can Be Applied to Stock Market Predictions

In the domain of stock market predictions, GP can be particularly useful for evolving strategies to make decisions such as buy, sell, or hold based on historical data. Each individual in the population could represent a different trading strategy, where each strategy is a combination of various indicators and decision rules processed to predict future prices or trends.

The fitness of each program is measured by how well it predicts the stock price movement and could be based on factors such and minimization of loss or maximization of gains during simulated trading.

### Genetic Programming in SQA: `SQA::GeneticProgram`

SQA ships its own evolutionary optimizer, `SQA::GeneticProgram`; no extra gem is needed. Strictly it is a genetic *algorithm*: an individual is a Hash of strategy parameters (genes), not a program tree. Each generation it scores every individual with your fitness block, keeps the best `elitism_count` unchanged, and fills the rest of the population by tournament selection, uniform crossover (at `crossover_rate`) and mutation (a child mutates at `mutation_rate`; each of its genes then has a 30% chance of being re-drawn from its allowed values).

```ruby
require 'sqa'

stock = SQA::Stock.new(ticker: 'AAPL')

gp = SQA::GeneticProgram.new(
  stock: stock,
  population_size: 20,   # default 50
  generations: 10,       # default 100
  mutation_rate: 0.15,
  crossover_rate: 0.7,
  elitism_count: 2
)

# The parameter space: each gene takes one value from its list
gp.define_genes(
  period: (7..30).to_a,
  buy_threshold: (20..40).to_a,
  sell_threshold: (60..80).to_a
)

# Fitness: higher is better. Here, the total return of a backtest.
gp.fitness do |genes|
  strategy = lambda do |prices|
    next :hold if prices.size <= genes[:period]

    rsi = SQAI.rsi(prices, period: genes[:period]).last
    if rsi < genes[:buy_threshold] then :buy
    elsif rsi > genes[:sell_threshold] then :sell
    else :hold
    end
  end

  SQA::Backtest.new(stock: stock, strategy: strategy, commission: 1.0).run.total_return
end

best = gp.evolve   # prints one line per generation
puts best.genes    # => { period: 12, buy_threshold: 33, sell_threshold: 71 }
puts best.fitness

gp.history.last    # => { generation:, best_fitness:, avg_fitness:, best_genes: }
```

`evolve` raises unless both `define_genes` and `fitness` have been called. A fitness block that raises scores `-Infinity`, so that individual is bred out. `examples/03_genetic_programming.rb` is a complete, runnable version.

### Considerations

- **Data and Fitness Function**: The quality and relevance of input data are critical. The fitness function in a real scenario needs to simulate trading with transaction costs, slippage, and potentially more complex strategies including multiple technical indicators.
- **Program Representation**: `SQA::GeneticProgram` represents a trading strategy by the genes corresponding to its parameters.
- **Evaluation**: It's important to evaluate your model on unseen data to ensure it generalizes well and doesn't overfit the historical data.

### Conclusion

Utilizing genetic programming in financial settings requires careful consideration of genetic representation, fitness function design, and evaluation methodologies. While our example is basic, real-world applications require a more robust and thorough implementation providing significant opportunities to discover innovative trading strategies.

Despite the basic example, real-world financial applications would need a much more robust and thorough implementation considering various factors like transaction costs, slippage, and more sophisticated financial metrics for performance evaluations. Genetic programming in Ruby or any other language can help discover potentially profitable and creative trading strategies but should be approached with caution, rigorous evaluation, and thorough backtesting.

