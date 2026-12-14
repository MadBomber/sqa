# Volume Breakout Strategy

## Overview

Identifies price breakouts confirmed by high trading volume for stronger signal reliability.

## How It Works

Looks for:
1. Price breaking above recent high or below recent low
2. Volume exceeding 1.5x the average volume

The recent high and low are taken over the 20 prices *before* the latest one. The average volume is the mean of the last 20 volumes (including the latest).

## Trading Signals

### Buy Signal
- Latest price closes above the prior 20-period high, and the previous price was at or below it (a fresh breakout)
- Latest volume > 1.5× average volume

### Sell Signal
- Latest price closes below the prior 20-period low, and the previous price was at or above it
- Latest volume > 1.5× average volume

### Hold Signal
Anything else, including fewer than 20 prices or volumes.

## Vector Fields

| Field | Required | Description |
|-------|----------|-------------|
| `prices` | Yes | Price history, oldest first (20+ values) |
| `volumes` | Yes | Volume history aligned with `prices` (20+ values) |

`SQA::Backtest` passes strategy classes a vector without `volumes`, so this strategy always holds there; use it with your own vectors or `SQA::Stream` (whose vectors include `volumes`).

## Usage Example

```ruby
prices = stock.df["adj_close_price"].to_a
volumes = stock.df["volume"].to_a

vector = OpenStruct.new(
  prices: prices,
  volumes: volumes
)

signal = SQA::Strategy::VolumeBreakout.trade(vector)
```

## Characteristics

- **Complexity**: Medium
- **Best Market**: Breakout/trending
- **Win Rate**: 50-60%

## Strengths

✅ Volume confirmation reduces false breakouts  
✅ Catches strong moves  
✅ Clear entry points  

## Weaknesses

❌ Rare signals  
❌ Can whipsaw on false breakouts  
❌ Requires both price and volume data  

