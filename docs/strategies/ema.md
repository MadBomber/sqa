# EMA (Exponential Moving Average) Strategy

## Overview

Works like the [SMA strategy](sma.md) but uses an exponential moving average, which gives more weight to recent prices and so responds faster to price changes.

## How It Works

- Computes a 20-period EMA (`SQA::Strategy::EMA::PERIOD`) from `vector.prices`, or uses `vector.ema` if you supply it
- Compares the latest price with the latest EMA value

It needs at least 20 prices; with fewer it returns `:hold`.

## Trading Signals

### Buy Signal
Latest price is above the 20-period EMA.

### Sell Signal
Latest price is below the 20-period EMA.

### Hold Signal
Price equals the EMA, or there is not enough data.

## Vector Fields

| Field | Required | Description |
|-------|----------|-------------|
| `prices` | Yes | Price history, oldest first (20+ values) |
| `ema` | No | Precomputed EMA (latest value or series); computed from `prices` when absent |

A legacy pre-classified `ema: { trend: :up }` / `{ trend: :down }` maps directly to `:buy` / `:sell`.

## Usage Example

```ruby
prices = stock.df["adj_close_price"].to_a

vector = OpenStruct.new(prices: prices)

signal = SQA::Strategy::EMA.trade(vector)
# => :buy when price > EMA(20), :sell when price < EMA(20)
```

## Characteristics

- **Complexity**: Low
- **Best Market**: Trending
- **Win Rate**: 45-55%

## Strengths

✅ Faster than SMA  
✅ Better for short-term trading  
✅ Reduces lag  

## Weaknesses

❌ More false signals  
❌ Still lags in fast markets  

