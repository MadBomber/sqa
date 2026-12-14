# Stochastic Oscillator Strategy

## Overview

Compares closing price to the price range over a period to identify overbought/oversold conditions and momentum changes.

## How It Works

Calculates two lines:
- **%K Line**: (Current Close - Lowest Low) / (Highest High - Lowest Low) × 100
- **%D Line**: 3-period SMA of %K

Range: 0-100

## Trading Signals

The crossover is checked over the last two bars, so a signal fires only on the bar where it happens.

### Buy Signal
- %K crosses above %D (previous %K <= previous %D, current %K > current %D)
- Current %K below 20 (oversold zone)

### Sell Signal
- %K crosses below %D (previous %K >= previous %D, current %K < current %D)
- Current %K above 80 (overbought zone)

### Hold Signal
Anything else, including too little history or an indicator error.

## Vector Fields

The strategy reads only `vector.prices` (oldest first, at least 14 values) and computes the oscillator itself with `SQAI.stoch`, requesting `fastk_period: 14, slowk_period: 3, slowd_period: 3`. Because the vector carries no highs or lows, the closing price series stands in for high, low and close. `stoch_k` / `stoch_d` fields on the vector are ignored.

> **Note:** the current `sqa-tai` `stoch` ignores its `fastk_period:` / `slowk_period:` / `slowd_period:` keywords and always uses TA-Lib's defaults (5, 3, 3). This affects both the strategy and direct `SQAI.stoch` calls like the one below.

## Usage Example

```ruby
prices = stock.df["adj_close_price"].to_a

vector = OpenStruct.new(prices: prices)

signal = SQA::Strategy::Stochastic.trade(vector)
# => :buy, :sell, or :hold

# To inspect %K and %D from real highs and lows (two Arrays, oldest first)
high  = stock.df["high_price"].to_a
low   = stock.df["low_price"].to_a
close = stock.df["adj_close_price"].to_a

stoch_k, stoch_d = SQAI.stoch(
  high, low, close,
  fastk_period: 14,
  slowk_period: 3,
  slowd_period: 3
)
```

## Characteristics

- **Complexity**: Medium
- **Best Market**: Range-bound
- **Win Rate**: 50-60%

## Strengths

✅ Good for reversals  
✅ Works in ranging markets  
✅ Early signals  

## Weaknesses

❌ Many false signals in trends  
❌ Can stay overbought/oversold  

