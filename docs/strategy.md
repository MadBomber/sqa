# Strategy Framework

A comprehensive guide to SQA's trading strategy architecture.

## Overview

A strategy in SQA is a set of rules that analyze technical indicators and market data to generate trading signals. The `SQA::Strategy` class provides the framework for managing and executing multiple strategies.

## Architecture

![Strategy Flow](assets/images/strategy-flow.svg)

## The Strategy Pattern

All SQA strategies follow a common interface:

```ruby
class SQA::Strategy::YourStrategy
  def self.trade(vector)
    # Analyze the vector (OpenStruct with indicator data)
    # Return :buy, :sell, or :hold
  end
end
```

### The Vector

The vector is an `OpenStruct` containing all the data a strategy needs to make a decision. Prices are oldest-first and indicator values come from `SQAI`:

```ruby
require 'ostruct'

prices = stock.df["adj_close_price"].to_a

vector = OpenStruct.new(
  prices:  prices,                              # used by SMA, EMA, MACD, Bollinger Bands, Stochastic
  volumes: stock.df["volume"].to_a,             # used by Volume Breakout
  rsi:     SQAI.rsi(prices, period: 14).last    # used by RSI
)
```

Each built-in strategy reads only the fields it needs and returns `:hold` when they are missing or there is not enough history. Most compute their indicator from `vector.prices` themselves; see each strategy's page for the fields it reads.

When a strategy class is handed to `SQA::Backtest`, the vector it receives on each bar holds only `prices` (the history up to that bar) and `rsi` (the latest RSI(14), once there are 14 prices). An `SQA::Strategy` instance given to `SQA::Backtest` also gets `sma_20` and `sma_50`.

## Using the Strategy Framework

### Managing Multiple Strategies

```ruby
# Create a strategy manager
strategy = SQA::Strategy.new

# Add strategies
strategy.add SQA::Strategy::RSI
strategy.add SQA::Strategy::MACD
strategy.add SQA::Strategy::BollingerBands

# Execute all strategies (one signal per strategy, in the order added)
signals = strategy.execute(vector)
# => [:hold, :hold, :buy]

# Count votes for consensus
buy_votes = signals.count(:buy)
sell_votes = signals.count(:sell)
```

### Auto-Loading Strategies

`auto_load` (re)loads the strategy source files in `lib/sqa/strategy/`, printing `loading <name> ... done` for each. It does **not** add anything to the strategy collection; use `add` for that. All built-in strategies are already loaded by `require 'sqa'`.

```ruby
strategy = SQA::Strategy.new

# Load every strategy file except common.rb (the default)
strategy.auto_load

# Load specific strategy files only (names are file basenames)
strategy.auto_load(only: [:rsi, :macd])

# Load all except certain files
strategy.auto_load(except: [:random, :common])

strategy.strategies  # => [] -- still empty until you call add
```

### Listing Available Strategies

```ruby
strategy = SQA::Strategy.new
available = strategy.available
# => [SQA::Strategy::RSI, SQA::Strategy::MACD, ...]
```

`available` returns every loaded class whose name starts with `SQA::Strategy::`, in no particular order.

## Built-in Strategies

SQA includes 12 built-in trading strategies:

### Trend-Following

| Strategy | Description | Best For |
|----------|-------------|----------|
| **SMA** | Price above/below its 20-period SMA | Trending markets |
| **EMA** | Price above/below its 20-period EMA | Faster trend detection |
| **MACD** | MACD line / signal line crossovers | Momentum + trend |

### Momentum

| Strategy | Description | Best For |
|----------|-------------|----------|
| **RSI** | Relative Strength Index (oversold/overbought) | Range-bound markets |
| **Stochastic** | Stochastic oscillator crossovers | Short-term reversals |

### Volatility

| Strategy | Description | Best For |
|----------|-------------|----------|
| **Bollinger Bands** | Price touching volatility bands | Volatile markets |
| **Volume Breakout** | High volume price breakouts | Breakout trading |

### Advanced

| Strategy | Description | Best For |
|----------|-------------|----------|
| **KBS** | Knowledge-Based System with RETE engine | Complex rule combinations |
| **Consensus** | Majority vote of five internal votes (currently random placeholders) | Demonstration only |
| **Mean Reversion** (`MR`) | Sells when the caller sets `vector.mr` | Range-bound markets |
| **Market Profile** (`MP`) | Buys at `:support`, sells at `:resistance` | Range-bound markets |
| **Random** | Random signal (about 1/3 each) | Testing |

## Creating Custom Strategies

### Basic Template

```ruby
# lib/my_strategies/awesome_strategy.rb

class SQA::Strategy::AwesomeStrategy
  def self.trade(vector)
    return :hold unless usable?(vector)

    # Your trading logic here
    if buy_condition?(vector)
      :buy
    elsif sell_condition?(vector)
      :sell
    else
      :hold
    end
  end

  def self.usable?(vector)
    vector.rsi && vector.prices.to_a.size >= 50
  end

  def self.above_trend?(vector)
    vector.prices.last > SQAI.sma(vector.prices, period: 50).last
  end

  # Oversold dip in an uptrend
  def self.buy_condition?(vector)
    vector.rsi < 30 && above_trend?(vector)
  end

  # Overbought rally in a downtrend
  def self.sell_condition?(vector)
    vector.rsi > 70 && !above_trend?(vector)
  end
end
```

### Using Your Strategy

```ruby
require_relative 'my_strategies/awesome_strategy'

# Execute directly
signal = SQA::Strategy::AwesomeStrategy.trade(vector)

# Or add to strategy manager
strategy = SQA::Strategy.new
strategy.add SQA::Strategy::AwesomeStrategy
```

### Strategy with Configuration

```ruby
class SQA::Strategy::ConfigurableRSI
  @oversold_threshold = 30
  @overbought_threshold = 70

  class << self
    attr_accessor :oversold_threshold, :overbought_threshold

    def trade(vector)
      rsi_value = vector.rsi
      return :hold if rsi_value.nil?

      if rsi_value < oversold_threshold
        :buy
      elsif rsi_value > overbought_threshold
        :sell
      else
        :hold
      end
    end
  end
end

# Configure before using
SQA::Strategy::ConfigurableRSI.oversold_threshold = 25
SQA::Strategy::ConfigurableRSI.overbought_threshold = 75
```

## Combining Strategies

### Majority Vote

`SQA::Strategy#execute` returns one signal per strategy, so a majority vote is a tally away. (The built-in `SQA::Strategy::Consensus` class does not combine other strategies; its votes are currently random placeholders. See [Consensus](strategies/consensus.md). For ready-made voting use [`SQA::Ensemble`](advanced/ensemble.md).)

```ruby
# Simple majority vote
signals = strategy.execute(vector)
# => [:buy, :buy, :hold, :sell]

consensus = signals.group_by(&:itself)
                   .transform_values(&:count)
                   .max_by { |_, v| v }
                   .first
# => :buy (2 votes vs 1 each for hold/sell)
```

### Weighted Voting

```ruby
# Assign weights to strategies
weights = {
  SQA::Strategy::RSI => 2.0,      # RSI gets double weight
  SQA::Strategy::MACD => 1.5,     # MACD gets 1.5x weight
  SQA::Strategy::SMA => 1.0       # SMA gets normal weight
}

# Calculate weighted consensus
weighted_votes = { buy: 0.0, sell: 0.0, hold: 0.0 }
weights.each do |strategy_class, weight|
  weighted_votes[strategy_class.trade(vector)] += weight
end

final_signal = weighted_votes.max_by { |_, v| v }.first
```

## Testing Strategies

### Unit Testing

```ruby
# test/strategy/awesome_strategy_test.rb
require 'minitest/autorun'
require 'ostruct'

class AwesomeStrategyTest < Minitest::Test
  def test_buy_signal_on_oversold_uptrend
    vector = OpenStruct.new(rsi: 25, prices: (1..60).map(&:to_f))

    assert_equal :buy, SQA::Strategy::AwesomeStrategy.trade(vector)
  end

  def test_sell_signal_on_overbought_downtrend
    vector = OpenStruct.new(rsi: 75, prices: (1..60).map(&:to_f).reverse)

    assert_equal :sell, SQA::Strategy::AwesomeStrategy.trade(vector)
  end

  def test_hold_without_enough_history
    vector = OpenStruct.new(rsi: 25, prices: [100.0, 101.0])

    assert_equal :hold, SQA::Strategy::AwesomeStrategy.trade(vector)
  end
end
```

### Backtesting

```ruby
backtest = SQA::Backtest.new(
  stock: stock,
  strategy: SQA::Strategy::AwesomeStrategy,
  initial_capital: 10_000
)

results = backtest.run
puts "Return: #{(results.total_return * 100).round(2)}%"
puts "Sharpe: #{results.sharpe_ratio}"
```

## Strategy Internals

### How Strategies Process Data

1. **Data Preparation**: Raw price data is converted to indicators
2. **Vector Creation**: Indicators are packaged into an OpenStruct
3. **Strategy Execution**: Each strategy analyzes the vector
4. **Signal Generation**: Strategy returns `:buy`, `:sell`, or `:hold`
5. **Aggregation**: Signals can be combined for consensus

### Data Ordering

All indicator data in SQA follows **ascending chronological order** (oldest first):

```ruby
# prices[0] = oldest price
# prices[-1] = most recent price

prices = stock.df["adj_close_price"].to_a
rsi = SQAI.rsi(prices, period: 14)

# rsi.last is the most recent RSI value
current_rsi = rsi.last
```

## Best Practices

### 1. Keep Strategies Simple

```ruby
# GOOD: Clear, single-purpose logic
def self.trade(vector)
  vector.rsi < 30 ? :buy : :hold
end

# BAD: Complex nested conditions
def self.trade(vector)
  if vector.rsi < 30
    if vector.macd[:histogram] > 0
      if vector.volume > vector.avg_volume * 1.5
        # ... more nesting ...
      end
    end
  end
end
```

### 2. Use Named Parameters in Vectors

```ruby
# GOOD: Self-documenting
vector = OpenStruct.new(
  rsi_value: rsi.last,
  rsi_trend: rsi.last < 30 ? :oversold : :neutral,
  sma_20: sma_20.last,
  sma_50: sma_50.last
)

# BAD: Magic numbers
vector = OpenStruct.new(
  val1: 28.5,
  val2: 150.0,
  val3: 148.0
)
```

### 3. Handle Edge Cases

```ruby
def self.trade(vector)
  return :hold if vector.rsi.nil?
  return :hold if vector.prices.nil? || vector.prices.empty?

  # Main logic here
end
```

### 4. Document Your Strategy

```ruby
# Dual Moving Average Crossover Strategy
#
# Generates buy signals when short MA crosses above long MA,
# sell signals when short MA crosses below long MA.
#
# Parameters:
#   vector.sma_short - Short-term SMA (e.g., 20-day)
#   vector.sma_long - Long-term SMA (e.g., 50-day)
#
# Returns:
#   :buy - Short MA > Long MA (bullish crossover)
#   :sell - Short MA < Long MA (bearish crossover)
#   :hold - No clear signal
#
class SQA::Strategy::DualMA
  def self.trade(vector)
    # ...
  end
end
```

## Related Documentation

- [Trading Strategies Reference](strategies/index.md) - Details on each built-in strategy
- [Custom Strategies](strategies/custom.md) - Guide to creating your own
- [Backtesting](advanced/backtesting.md) - Test strategies on historical data
- [Technical Indicators](indicators/index.md) - Calculate indicator values
