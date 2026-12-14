# Strategy Generator

## Overview

Reverse-engineer profitable trades to discover patterns and automatically generate executable trading strategies.

## How It Works

1. **Identify Profitable Points**: Find local minima/maxima (inflection points) whose price, within the next `fpop` bars, rose at least `min_gain_percent` or fell at least `min_loss_percent`
2. **Capture Indicator States**: Record indicator states at those points: `rsi`, `stoch` (`:oversold`/`:neutral`/`:overbought`), `macd_crossover` (`:bullish`/`:bearish`/`:none`), `macd_position`, `sma_cross` (`:golden`/`:death`), `bb_position`, `price_vs_ema` and `volume` (`:high`/`:normal`/`:low`), plus the raw `rsi_value`
3. **Mine Patterns**: Count every combination of one to three of those states
4. **Generate Strategies**: Build executable strategies (Proc, Class or KBS) from patterns

## Quick Start

```ruby
require 'sqa'

# Load stock data
stock = SQA::Stock.new(ticker: 'AAPL')

# Create generator
generator = SQA::StrategyGenerator.new(
  stock: stock,
  min_gain_percent: 10.0,  # Minimum 10% profit
  fpop: 10                  # Look ahead 10 periods
)

# Discover patterns (prints progress to STDOUT)
patterns = generator.discover_patterns

# Generate a strategy (a callable returning :buy or :hold) from the first pattern
strategy = generator.generate_strategy(pattern_index: 0)

prices = stock.df["adj_close_price"].to_a
vector = OpenStruct.new(prices: prices, rsi: SQAI.rsi(prices, period: 14))
signal = strategy.call(vector)
```

A generated strategy returns `:buy` when every condition of its pattern
matches the vector, otherwise `:hold`. It can only read three conditions from
a vector: `rsi` (from `vector.rsi`, a value or a series), `stoch` (from
`vector.stoch_k`) and `macd_crossover` (from `vector.macd`, a
`[macd_line, signal_line]` pair). A pattern that includes any other condition
(`sma_cross`, `volume`, ...) never matches, so it always holds.

## Configuration

```ruby
generator = SQA::StrategyGenerator.new(
  stock: stock,
  min_gain_percent: 10.0,      # Minimum profit required
  min_loss_percent: -5.0,      # Loss threshold (defaults to -min_gain_percent)
  fpop: 10,                    # Future periods to analyze
  inflection_window: 3,        # Window for detecting local min/max
  max_fpl_risk: 20.0,          # Optional: skip points whose FPL risk exceeds this
  required_fpl_directions: [:UP]  # Optional: keep only these FPL directions
)

# Minimum pattern occurrences is set when discovering patterns (default 2)
patterns = generator.discover_patterns(min_pattern_frequency: 3)
```

A point that clears the loss threshold counts as an opportunity too (its gain
is negative), so a pattern's `avg_gain` can be below `min_gain_percent`.

## Discovering Patterns

```ruby
patterns = generator.discover_patterns

patterns.each_with_index do |pattern, i|
  puts "\nPattern #{i}:"
  puts "  Frequency: #{pattern.frequency} occurrences"
  puts "  Avg Gain: #{pattern.avg_gain.round(2)}%"
  puts "  Success Rate: #{pattern.success_rate.round(2)}%"

  puts "  Conditions:"
  pattern.conditions.each do |indicator, state|
    puts "    - #{indicator}: #{state}"
  end
end
```

`success_rate` is the pattern's frequency as a percentage of all profitable
points, not a backtested win rate. Patterns are sorted by success rate, then
average gain. Each pattern also has `avg_holding_days`, `occurrences` (the
profitable points) and `context`.

`generator.print_patterns(max_patterns: 10)` prints the same report, and
`generator.export_patterns('patterns.csv')` writes it to CSV.

## Generating Strategies

```ruby
# strategy_type: :proc (default), :class, or :kbs
strategy_class = generator.generate_strategy(
  pattern_index: 0,
  strategy_type: :class
)

# The generated (anonymous) class responds to .trade like the built-in
# strategies; .pattern returns its conditions
signal = strategy_class.trade(vector)
strategy_class.pattern  # => { rsi: :oversold, macd_crossover: :bullish }

# :kbs returns a SQA::Strategy::KBS with one rule built from the pattern
kbs = generator.generate_strategy(pattern_index: 0, strategy_type: :kbs)

# Or generate the top N patterns at once
strategies = generator.generate_strategies(top_n: 5, strategy_type: :class)
```

## Context-Aware Patterns

```ruby
# Include market context in pattern discovery
patterns = generator.discover_context_aware_patterns(
  analyze_regime: true,     # Include bull/bear/sideways
  analyze_seasonal: true,   # Include month/quarter
  sector: :technology       # Sector classification
)

# Patterns include context
pattern = patterns.first
puts "Valid in: #{pattern.context.valid_months}"      # => [10, 11, 12]
puts "Market regime: #{pattern.context.market_regime}" # => :bull
puts "Sector: #{pattern.context.sector}"               # => :technology

# Check a pattern before using it
pattern.context.valid_for?(date: Date.today, regime: :bull, sector: :technology)
```

The regime is the stock's *current* regime (`SQA::MarketRegime.detect`), and
every pattern gets the same context. Valid months and quarters are filled in
only when `SQA::SeasonalAnalyzer` finds a seasonal pattern; otherwise they
stay empty, which `valid_for?` treats as "any date".

## Walk-Forward Validation

```ruby
# Prevent overfitting with out-of-sample testing
result = generator.walk_forward_validate(
  train_size: 250,  # Training period (days)
  test_size: 60,    # Testing period (days)
  step_size: 30     # Days to step forward each iteration
)

puts "Iterations: #{result[:total_iterations]}"
puts "Validated patterns: #{result[:validated_patterns].size}"
result[:validation_results]  # per-iteration out-of-sample results
```

Each iteration discovers patterns on the training window and backtests every
one on the following test window. Each entry of `validation_results` has
`:iteration`, `:pattern`, `:train_period`, `:test_period`, `:test_return`,
`:test_sharpe` and `:test_max_drawdown`. A pattern is validated when its test
return is positive and its test Sharpe ratio is above 0.5. Windows are counted
in bars, and only windows where `train_size + test_size` fit inside the data
are run.

## Example Output

`generate_strategy` does not write source code; it builds the strategy in
memory. A `:class` strategy behaves like this:

```ruby
strategy_class = generator.generate_strategy(pattern_index: 0, strategy_type: :class)

strategy_class.pattern
# => { rsi: :oversold, macd_crossover: :bullish }

prices = stock.df["adj_close_price"].to_a
macd, signal_line, _hist = SQAI.macd(prices)
vector = OpenStruct.new(
  rsi:  SQAI.rsi(prices, period: 14),
  macd: [macd, signal_line]
)

strategy_class.trade(vector)  # => :buy only if RSI is oversold AND MACD just crossed up
```

## Best Practices

1. **Use Sufficient Data**: At least 1-2 years of historical data
2. **Validate Patterns**: Use walk-forward testing
3. **Filter by Support**: Require minimum pattern occurrences (3-5)
4. **Consider Context**: Include market regime and seasonality
5. **Backtest Generated Strategies**: Always test before using live

## Related

- [Genetic Programming](../genetic_programming.md) - Optimize strategy parameters
- [KBS Strategy](../strategies/kbs.md) - Rule-based strategies
- [Backtesting](backtesting.md) - Test discovered strategies

