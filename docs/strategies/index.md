# Trading Strategies

Explore SQA's comprehensive suite of trading strategies.

## Overview

SQA provides 12 built-in trading strategies, from simple moving average trend filters to advanced rule-based systems. All strategies follow a common interface and can be easily backtested or combined.

## Strategy Categories

### Trend-Following Strategies
Strategies that identify and follow market trends:

- **SMA Strategy** - Price above/below its 20-period Simple Moving Average
- **EMA Strategy** - Price above/below its 20-period Exponential Moving Average
- **MACD Strategy** - MACD line / signal line crossovers

### Momentum Strategies
Strategies based on price momentum and oscillators:

- **RSI Strategy** - Relative Strength Index (oversold/overbought)
- **Stochastic Strategy** - Stochastic oscillator crossovers

### Volatility Strategies
Strategies that use volatility measures:

- **Bollinger Bands Strategy** - Price touches bands

### Volume Strategies
Strategies incorporating volume analysis:

- **Volume Breakout** - High volume price breakouts

### Mean Reversion
Strategies assuming prices return to average:

- **Mean Reversion Strategy** (`MR`) - Sells when the caller flags price as stretched (`vector.mr`)
- **Market Profile Strategy** (`MP`) - Buys at support, sells at resistance (`vector.market_profile`)

### Advanced Strategies
Complex, rule-based approaches:

- **KBS Strategy** - Knowledge-Based System with RETE engine
- **Consensus Strategy** - Majority vote of five internal votes (currently random placeholders)

### Testing

- **Random Strategy** - Random `:buy`/`:sell`/`:hold`, useful as a baseline

## Using Strategies

### Basic Usage

```ruby
require 'sqa'
require 'ostruct'

# Create data vector
vector = OpenStruct.new(
  rsi: { trend: :over_sold },
  prices: [100, 102, 105, 103, 107]
)

# Execute strategy
signal = SQA::Strategy::RSI.trade(vector)
# => :buy (the legacy { trend: :over_sold } shape maps straight to :buy)
```

The RSI strategy also accepts a plain number (`rsi: 25.0`) and, when `rsi` is absent, computes RSI(14) from `prices` (15+ prices needed).

### Backtesting

```ruby
backtest = SQA::Backtest.new(
  stock: stock,
  strategy: SQA::Strategy::MACD,
  initial_capital: 10_000
)

results = backtest.run
puts "Return: #{(results.total_return * 100).round(2)}%"
```

## Strategy Comparison

| Strategy | Complexity | Best For | Typical Win Rate |
|----------|------------|----------|------------------|
| SMA | Low | Trending markets | 45-55% |
| RSI | Low | Range-bound markets | 50-60% |
| MACD | Medium | Trending markets | 45-55% |
| Bollinger Bands | Medium | Volatile markets | 50-60% |
| KBS | High | Complex rules | Varies |

## Next Steps

- [Built-in Strategies](bollinger-bands.md) - Explore each strategy in detail
- [Custom Strategies](custom.md) - Create your own strategies
- [Backtesting](../advanced/backtesting.md) - Test strategies historically
