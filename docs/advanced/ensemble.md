# Ensemble Strategies

Combine multiple strategies with voting and meta-learning.

## Basic Ensemble

```ruby
require 'ostruct'

ensemble = SQA::Ensemble.new(
  strategies: [
    SQA::Strategy::RSI,
    SQA::Strategy::MACD,
    SQA::Strategy::BollingerBands
  ],
  voting_method: :majority
)

# Each strategy's .trade receives the same vector
vector = OpenStruct.new(prices: stock.df["adj_close_price"].to_a)
signal = ensemble.signal(vector)  # => :buy, :sell, or :hold
```

A strategy that raises while voting counts as `:hold`. When scores tie, `:buy`
wins over `:sell`, and `:sell` over `:hold`.

## Voting Methods

### Majority Voting
```ruby
voting_method: :majority  # Most common signal wins (the default)
```

### Weighted Voting
```ruby
voting_method: :weighted
weights: [0.5, 0.3, 0.2]  # One per strategy; equal weights if omitted
```

### Unanimous
```ruby
voting_method: :unanimous  # :buy/:sell only if all agree, otherwise :hold
```

### Confidence-Based
```ruby
voting_method: :confidence  # Weight by confidence scores (start at 0.5)

# Feed back whether each strategy's call was right
ensemble.update_confidence(SQA::Strategy::RSI, true)
ensemble.update_confidence(SQA::Strategy::MACD, false)
```

## Dynamic Weighting

`update_weight` records a performance figure (e.g. a trade's return) for the
strategy at an index, then recalculates every weight from the average of each
strategy's last 10 recorded figures, normalized to sum to 1.0.

```ruby
ensemble.update_weight(0, 0.12)   # RSI (index 0) returned 12%
ensemble.update_weight(1, -0.03)  # MACD (index 1) lost 3%

ensemble.weights  # => [0.76, 0.05, 0.19]
```

## Strategy Rotation

```ruby
# Select a strategy for the current market
selected = ensemble.rotate(stock)  # => e.g. SQA::Strategy::MR
```

`rotate` detects the market regime and volatility with
`SQA::MarketRegime.detect(stock)` and looks them up in a fixed preference
table (`select_strategy(market_regime:, volatility:)`); for example a
sideways, low-volatility market picks `SQA::Strategy::MR`. The selected class
need not be one of the ensemble's own strategies.

## Backtest Comparison

```ruby
comparison = ensemble.backtest_comparison(stock)
# => { ensemble: Results, "SQA::Strategy::RSI" => Results, ... }

comparison.each do |name, results|
  puts "#{name}: Return = #{(results.total_return * 100).round(2)}%"
end
```

`ensemble.statistics` returns the weights, confidence scores, performance
history, and best and worst strategies.
