# MACD Strategy

## Overview

Moving Average Convergence Divergence (MACD) is a trend-following momentum indicator that shows the relationship between two moving averages.

## How It Works

MACD consists of three components:
- **MACD Line**: 12-period EMA - 26-period EMA
- **Signal Line**: 9-period EMA of MACD Line
- **Histogram**: MACD Line - Signal Line

## Trading Signals

The strategy compares the last two bars of the MACD and signal lines, so a signal fires only on the bar where the crossover happens.

### Buy Signal (Bullish Crossover)
MACD line crosses **above** the signal line (previous MACD <= previous signal, current MACD > current signal).

```ruby
SQA::Strategy::MACD.trade(vector)  # => :buy
```

### Sell Signal (Bearish Crossover)
MACD line crosses **below** the signal line (previous MACD >= previous signal, current MACD < current signal).

```ruby
SQA::Strategy::MACD.trade(vector)  # => :sell
```

### Hold Signal
No crossover on the latest bar, fewer than 35 prices, or an indicator error.

## Vector Fields

The strategy reads only `vector.prices` (oldest first, at least 35 values) and computes MACD(12, 26, 9) itself with `SQAI.macd`. A `macd` field on the vector is ignored.

## Usage Example

```ruby
stock = SQA::Stock.new(ticker: 'AAPL')
prices = stock.df["adj_close_price"].to_a

vector = OpenStruct.new(prices: prices)

signal = SQA::Strategy::MACD.trade(vector)
# => :buy, :sell, or :hold

# To inspect the lines yourself (each is an Array, oldest first)
macd_line, signal_line, histogram = SQAI.macd(
  prices,
  fast_period: 12,
  slow_period: 26,
  signal_period: 9
)
```

## Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| Fast Period | 12 | Fast EMA period |
| Slow Period | 26 | Slow EMA period |
| Signal Period | 9 | Signal line EMA period |

These periods are fixed in the strategy; they are not configurable through the vector.

## Characteristics

| Attribute | Value |
|-----------|-------|
| Complexity | Medium |
| Best Market | Trending |
| Win Rate | 45-55% |
| Time Horizon | Medium to long term |

## Strengths

- ✅ Excellent trend following
- ✅ Combines trend and momentum
- ✅ Clear crossover signals
- ✅ Can detect trend changes early

## Weaknesses

- ❌ Lags in fast markets
- ❌ Whipsaws in ranging markets
- ❌ False signals during consolidation

## Tips

1. **Confirm with Trend**: Best in established trends
2. **Histogram Divergence**: Watch for divergence with price
3. **Zero Line Cross**: Additional confirmation signal
4. **Multiple Timeframes**: Align daily and weekly signals

## Related Strategies

- [EMA](ema.md) - Uses moving average crossovers
- [SMA](sma.md) - Similar crossover approach
- [RSI](rsi.md) - Complementary momentum indicator

## Further Reading

- [MACD on Investopedia](https://www.investopedia.com/terms/m/macd.asp)
