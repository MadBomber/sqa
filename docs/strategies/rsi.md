# RSI Strategy

## Overview

The Relative Strength Index (RSI) strategy identifies overbought and oversold conditions using momentum oscillators. It generates signals while RSI is at or beyond key thresholds.

## How It Works

RSI is a momentum oscillator that ranges from 0 to 100:
- **70 or above**: Overbought (sell signal)
- **30 or below**: Oversold (buy signal)
- **Between 30 and 70**: Neutral (hold)

## Trading Signals

### Buy Signal (RSI <= 30)
```ruby
SQA::Strategy::RSI.trade(OpenStruct.new(rsi: 25.0))  # => :buy
```

### Sell Signal (RSI >= 70)
```ruby
SQA::Strategy::RSI.trade(OpenStruct.new(rsi: 75.0))  # => :sell
```

## Vector Fields

`SQA::Strategy::RSI.trade` reads `vector.rsi` in any of these shapes:

| `vector.rsi` | Behavior |
|--------------|----------|
| Number (latest RSI value) | Compared to the 30/70 thresholds |
| Array (RSI series) | Its last non-nil value is compared to the thresholds |
| Hash `{ trend: :over_sold }` / `{ trend: :over_bought }` | Legacy shape: `:buy` / `:sell`; any other trend holds |
| Missing or `nil` | RSI(14) is computed from `vector.prices` (needs 15+ prices), otherwise `:hold` |

## Usage Example

```ruby
require 'sqa'
require 'ostruct'

stock = SQA::Stock.new(ticker: 'AAPL')
prices = stock.df["adj_close_price"].to_a

# Calculate RSI using TA-Lib
rsi_values = SQAI.rsi(prices, period: 14)

vector = OpenStruct.new(rsi: rsi_values.last)
signal = SQA::Strategy::RSI.trade(vector)
# => :buy, :sell, or :hold

# Or let the strategy compute RSI(14) from the prices itself
signal = SQA::Strategy::RSI.trade(OpenStruct.new(prices: prices))
```

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| Period | 14 | Number of periods when RSI is computed from `prices` |
| Oversold | 30 | Buy at or below (`SQA::Strategy::RSI::OVERSOLD`) |
| Overbought | 70 | Sell at or above (`SQA::Strategy::RSI::OVERBOUGHT`) |

These are constants, not arguments. To use other thresholds, compute RSI yourself and write a small custom strategy (see [Custom Strategies](custom.md)).

## Characteristics

| Attribute | Value |
|-----------|-------|
| Complexity | Low |
| Best Market | Range-bound, volatile |
| Win Rate | 50-60% |
| Time Horizon | Short to medium term |

## Strengths

- ✅ Simple and well-understood
- ✅ Works in ranging markets
- ✅ Can identify divergences
- ✅ Fast response to price changes

## Weaknesses

- ❌ Fails in strong trends
- ❌ Can stay overbought/oversold for extended periods
- ❌ Generates false signals

## Tips

1. **Combine with Trend**: Only take buy signals in uptrends
2. **Adjust Thresholds**: Use 20/80 for more conservative signals (in a custom strategy; the built-in thresholds are fixed)
3. **Watch Divergences**: Price makes new highs but RSI doesn't (bearish divergence)
4. **Volume Confirmation**: Stronger signals with high volume

## Related Strategies

- [Stochastic](stochastic.md) - Similar momentum oscillator
- [MACD](macd.md) - Trend-following momentum
- [Bollinger Bands](bollinger-bands.md) - Volatility-based signals

## Further Reading

- [RSI on Investopedia](https://www.investopedia.com/terms/r/rsi.asp)
- [Technical Indicators](../indicators/index.md)
