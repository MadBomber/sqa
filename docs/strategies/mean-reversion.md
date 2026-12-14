# Mean Reversion Strategy

## Overview

Based on the theory that prices tend to return to their average over time: a price stretched far above its average is expected to fall back.

The built-in strategy is `SQA::Strategy::MR`. It does not compute anything itself; it acts on a mean-reversion flag that you place on the vector.

## How It Works

`SQA::Strategy::MR.trade(vector)` reads `vector.mr`:
- **Truthy**: Price is expected to revert (sell)
- **Falsy or missing**: Hold

It never returns `:buy`.

## Trading Signals

### Sell Signal
`vector.mr` is truthy (you decided price is overextended).

### Hold Signal
`vector.mr` is `false`, `nil`, or not set.

## Usage Example

```ruby
prices = stock.df["adj_close_price"].to_a
sma = SQAI.sma(prices, period: 20)

current_price = prices.last
current_sma = sma.last
deviation = ((current_price - current_sma) / current_sma) * 100

# Flag mean reversion when price is more than 5% above its SMA
vector = OpenStruct.new(mr: deviation > 5.0)

signal = SQA::Strategy::MR.trade(vector)
# => :sell when flagged, otherwise :hold
```

For a two-sided version (buy when far below the average, sell when far above), write a [custom strategy](custom.md) using the same deviation calculation.

## Characteristics

- **Complexity**: Low
- **Best Market**: Range-bound, low volatility
- **Win Rate**: 55-65%

## Strengths

✅ High win rate in ranging markets  
✅ Clear mathematical basis  
✅ Works well with statistical analysis  

## Weaknesses

❌ Fails in trending markets  
❌ Can lead to "catching falling knives"  
❌ Requires stable market conditions  

