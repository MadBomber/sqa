# Consensus Strategy

## Overview

Makes trading decisions based on a majority vote, which reduces the risk of acting on a single false signal.

> **Note:** `SQA::Strategy::Consensus` is currently a skeleton of the voting pattern. Its five votes are internal placeholders, four of them random `:buy`/`:sell` votes and one fixed `:hold`, and the vector is ignored, so its output is effectively random. To vote across real strategies, use `SQA::Strategy#execute` and tally the results (below) or [`SQA::Ensemble`](../advanced/ensemble.md).

## How It Works

Collects 5 votes and counts them:
- **Majority Buy**: More buy signals than sell → Buy
- **Majority Sell**: More sell signals than buy → Sell
- **Tie**: Hold

`:hold` votes are not counted toward either side.

## Trading Signals

```ruby
votes = [:buy, :buy, :sell, :hold, :buy]

# Count: buy=3, sell=1 (hold ignored)
# Result: :buy (more buys than sells)
```

## Usage Example

```ruby
# The built-in class (placeholder votes; the vector is ignored)
signal = SQA::Strategy::Consensus.trade(OpenStruct.new)
# => :buy, :sell, or :hold

# A real consensus across built-in strategies
vector = OpenStruct.new(
  rsi: SQAI.rsi(prices, period: 14).last,
  prices: prices
)

strategy = SQA::Strategy.new
strategy.add SQA::Strategy::RSI
strategy.add SQA::Strategy::MACD
strategy.add SQA::Strategy::BollingerBands

votes = strategy.execute(vector)
signal = if votes.count(:buy) > votes.count(:sell) then :buy
         elsif votes.count(:sell) > votes.count(:buy) then :sell
         else :hold
         end
```

## Characteristics

- **Complexity**: Medium
- **Best Market**: All markets
- **Win Rate**: 50-60%
- **Reduces**: False signals

## Strengths

✅ Reduces false positives  
✅ More reliable than single strategy  
✅ Democratic decision making  
✅ Can combine different approaches  

## Weaknesses

❌ May be slower to act  
❌ Can dilute strong signals  
❌ Requires multiple data inputs  

## Tips

1. **Diverse Strategies**: Mix trend and momentum strategies
2. **Odd Number**: Use odd number of strategies to avoid ties
3. **Weighted Voting**: Consider weighting better-performing strategies
4. **Threshold**: Require super-majority (e.g., 4 out of 5) for higher conviction

