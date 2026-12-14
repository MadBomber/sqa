# Portfolio Optimizer

Multi-objective portfolio optimization for optimal asset allocation and rebalancing.

## Maximum Sharpe Portfolio

```ruby
# Get returns for multiple stocks
returns_matrix = ['AAPL', 'GOOGL', 'MSFT'].map do |ticker|
  stock = SQA::Stock.new(ticker: ticker)
  prices = stock.df["adj_close_price"].to_a
  prices.each_cons(2).map { |a, b| (b - a) / a }
end

# Find optimal weights
result = SQA::PortfolioOptimizer.maximum_sharpe(returns_matrix)

puts "Optimal Weights:"
puts "  AAPL: #{(result[:weights][0] * 100).round(2)}%"
puts "  GOOGL: #{(result[:weights][1] * 100).round(2)}%"
puts "  MSFT: #{(result[:weights][2] * 100).round(2)}%"
puts "\nExpected Sharpe: #{result[:sharpe].round(2)}"
```

Each row of `returns_matrix` is one asset's periodic returns; all rows must
cover the same periods. `maximum_sharpe`, `minimum_variance` and
`multi_objective` search 10,000 random weight sets, so results vary a little
between runs. `maximum_sharpe` returns `{ weights:, sharpe:, return:,
volatility: }` (return and volatility annualized over 252 periods) and
accepts `risk_free_rate:` (default `0.02`) and
`constraints: { min_weight:, max_weight: }`.

## Minimum Variance Portfolio

```ruby
result = SQA::PortfolioOptimizer.minimum_variance(returns_matrix)
# Lowest risk allocation => { weights:, variance:, volatility: }
```

## Risk Parity

```ruby
result = SQA::PortfolioOptimizer.risk_parity(returns_matrix)
# Inverse-volatility weights (an approximation of equal risk contribution)
# => { weights:, volatility: }
```

## Efficient Frontier

```ruby
frontier = SQA::PortfolioOptimizer.efficient_frontier(
  returns_matrix,
  num_portfolios: 50
)

frontier.each do |portfolio|
  puts "Return: #{portfolio[:return]}, Risk: #{portfolio[:volatility]}"
end
```

The frontier is `num_portfolios` random portfolios (each with `:weights`,
`:return`, `:volatility`, `:sharpe`), sorted by volatility.

## Multi-Objective Optimization

```ruby
result = SQA::PortfolioOptimizer.multi_objective(
  returns_matrix,
  objectives: {
    maximize_return: 0.4,
    minimize_volatility: 0.3,
    minimize_drawdown: 0.3
  }
)
# => { weights:, return:, volatility:, max_drawdown:, sharpe:, composite_score: }
```

Objective weights are normalized to sum to 1.0; with no `objectives:` the
three are weighted about equally.

## Rebalancing

```ruby
current_values = { 'AAPL' => 5_000.0, 'MSFT' => 3_000.0, 'GOOGL' => 2_000.0 }
target_weights = { 'AAPL' => 0.4, 'MSFT' => 0.4, 'GOOGL' => 0.2 }
prices         = { 'AAPL' => 150.0, 'MSFT' => 300.0, 'GOOGL' => 100.0 }

trades = SQA::PortfolioOptimizer.rebalance(
  current_values: current_values,
  target_weights: target_weights,
  total_value: 10_000.0,
  prices: prices
)

# trades => { 'AAPL' => { action: :sell, shares: 7, value: -1050.0, current_weight: 0.5, target_weight: 0.4 },
#             'MSFT' => { action: :buy, shares: 3, value: 900.0, current_weight: 0.3, target_weight: 0.4 } }
```

Holdings already within $1 of their target (GOOGL here) are left out.

