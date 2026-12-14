# SMA (Simple Moving Average) Strategy

## Overview

The SMA strategy is a trend filter: it compares the latest price with its 20-period simple moving average and trades in the direction of the trend.

## How It Works

- Computes a 20-period SMA (`SQA::Strategy::SMA::PERIOD`) from `vector.prices`, or uses `vector.sma` if you supply it
- Compares the latest price (`prices.last`) with the latest SMA value

It needs at least 20 prices; with fewer it returns `:hold`.

## Trading Signals

### Buy Signal (Uptrend)
Latest price is **above** the 20-period SMA.

### Sell Signal (Downtrend)
Latest price is **below** the 20-period SMA.

### Hold Signal
Price equals the SMA, or there is not enough data.

Note that the signal reflects the current state, not a crossover event: it stays `:buy` for as long as price remains above the SMA.

## Vector Fields

| Field | Required | Description |
|-------|----------|-------------|
| `prices` | Yes | Price history, oldest first (20+ values) |
| `sma` | No | Precomputed SMA (latest value or series); computed from `prices` when absent |

A legacy pre-classified `sma: { trend: :up }` / `{ trend: :down }` maps directly to `:buy` / `:sell`.

## Usage Example

```ruby
stock = SQA::Stock.new(ticker: 'AAPL')
prices = stock.df["adj_close_price"].to_a

vector = OpenStruct.new(prices: prices)

signal = SQA::Strategy::SMA.trade(vector)
# => :buy when price > SMA(20), :sell when price < SMA(20)
```

For a classic short/long moving average crossover (e.g. 50/200 golden cross), write a [custom strategy](custom.md).

## Characteristics

- **Complexity**: Low
- **Best Market**: Trending
- **Win Rate**: 45-55%

## Strengths

✅ Simple and reliable  
✅ Filters market noise  
✅ Identifies major trends  

## Weaknesses

❌ Significant lag  
❌ Late entry/exit  
❌ Poor in ranging markets  

