# KBS (Knowledge-Based Strategy)

## Overview

Advanced rule-based trading system using RETE forward-chaining inference engine. Combines multiple indicators with custom logic rules using the `kbs` (knowledge-based system) ruby gem.  A complete [documentation website for the `kbs` ruby gem is available.](https://madbomber.github.io/kbs)

## How It Works

Defines trading rules with conditions and actions:
- **Conditions** (`on`): Facts that must be true
- **Actions** (`perform`): What to do when conditions met

Each call to `execute(vector)`:

1. Resets working memory
2. Asserts market facts derived from the vector (see [Available Facts](#available-facts))
3. Runs the inference engine, letting matching rules assert `:signal` facts
4. Turns the `:signal` facts into `:buy`, `:sell`, or `:hold` (see [Confidence Levels](#confidence-levels))

`SQA::Strategy::KBS.trade(vector)` does the same with a fresh instance that has the default rules, so the class can be added to `SQA::Strategy` like any other strategy.

## Rule Definition

```ruby
strategy = SQA::Strategy::KBS.new(load_defaults: true)
kb = strategy.kb

# Add custom rule
strategy.add_rule :buy_oversold_uptrend do
  on :rsi, { level: :oversold }
  on :trend, { short_term: :up }
  perform do
    kb.assert(:signal, { action: :buy, confidence: :high })
  end
end
```

## Default Rules

The KBS strategy includes 10 default rules (loaded unless `load_defaults: false`):

| # | Rule | Conditions | Signal |
|---|------|------------|--------|
| 1 | `buy_oversold_uptrend` | RSI oversold, short-term trend up | buy, high |
| 2 | `sell_overbought_downtrend` | RSI overbought, short-term trend down | sell, high |
| 3 | `buy_macd_bullish` | Bullish MACD crossover, medium-term trend up | buy, medium |
| 4 | `sell_macd_bearish` | Bearish MACD crossover, medium-term trend down | sell, medium |
| 5 | `buy_bb_lower` | Price below lower Bollinger Band, short-term trend up | buy, medium |
| 6 | `sell_bb_upper` | Price above upper Bollinger Band, short-term trend down | sell, medium |
| 7 | `buy_stoch_oversold` | Stochastic oversold with bullish crossover, high volume | buy, high |
| 8 | `sell_stoch_overbought` | Stochastic overbought with bearish crossover, high volume | sell, high |
| 9 | `buy_golden_cross` | Short SMA above long SMA, high volume | buy, high |
| 10 | `sell_death_cross` | Short SMA below long SMA, high volume | sell, high |

## Usage Example

```ruby
# Use with default rules
strategy = SQA::Strategy::KBS.new(load_defaults: true)

# Provide market data
prices = stock.df["adj_close_price"].to_a
vector = OpenStruct.new(
  rsi: SQAI.rsi(prices, period: 14),
  prices: prices
)

signal = strategy.execute(vector)
# => :buy, :sell, or :hold

# Inspect the facts that were asserted
strategy.query_facts(:trend)
# => [#<KBS::Fact ... @attributes={short_term: :neutral, medium_term: :up, strength: :weak}>]
```

Only facts whose vector fields are present get asserted, so the more fields you supply, the more rules can fire. With just `rsi` and `prices`, only rule 1 or 2 can fire.

## Advanced Example

```ruby
# Create custom strategy without defaults
strategy = SQA::Strategy::KBS.new(load_defaults: false)
kb = strategy.kb

# Define sophisticated multi-condition rule
strategy.add_rule :strong_buy do
  on :rsi, { level: :oversold }
  on :macd, { crossover: :bullish }
  on :volume, { level: :high }
  without :position  # Don't buy if already holding

  perform do
    kb.assert(:signal, {
      action: :buy,
      confidence: :high,
      reason: :triple_confirmation
    })
  end
end

# Execute
signal = strategy.execute(vector)
```

## Confidence Levels

Signals include confidence scoring:
- **High**: 1.0
- **Medium**: 0.6
- **Low**: 0.3
- **Missing or any other value**: 0.5

Multiple rules can fire. The strategy averages the confidence of all buy signals and, separately, of all sell signals. It returns `:buy` when the buy average is higher than the sell average and at least 0.5, `:sell` in the mirror case, and `:hold` otherwise (including when no signal fired). A lone `:low` confidence signal therefore never trades on its own.

## Characteristics

- **Complexity**: High
- **Best Market**: All markets (depends on rules)
- **Win Rate**: Varies (50-70% with good rules)

## Strengths

- ✅ Highly customizable
- ✅ Combines multiple indicators
- ✅ Confidence scoring
- ✅ Forward-chaining inference
- ✅ Can encode expert knowledge

## Weaknesses

- ❌ Complex to configure
- ❌ Requires domain knowledge
- ❌ Can be slow with many rules
- ❌ Overfitting risk

## Tips

1. **Start Simple**: Begin with 2-3 rules
2. **Test Thoroughly**: Backtest each rule independently
3. **Avoid Conflicts**: Ensure rules don't contradict
4. **Use Confidence**: Combine weak signals for stronger conviction
5. **Monitor Performance**: Track which rules fire most often

## Available Facts

The KBS strategy asserts these fact types, each only when its vector fields are present. Indicator fields may be a single latest value or a series (the last value is used); crossovers need series.

| Fact | Vector fields | Attributes |
|------|---------------|------------|
| `:rsi` | `rsi` | `value`, `level` (`:oversold` < 30, `:overbought` > 70, else `:neutral`) |
| `:macd` | `macd` as `[macd_line, signal_line, histogram]` (e.g. `SQAI.macd(prices)`) | `line`, `signal`, `histogram`, `crossover` (`:bullish`/`:bearish`/`:none`) |
| `:trend` | `prices` (20+ values) | `short_term`, `medium_term` (`:up`/`:down`/`:neutral`), `strength` (`:strong`/`:moderate`/`:weak`) |
| `:sma_crossover` | `sma_short`, `sma_long` | `short`, `long`, `signal` (`:bullish` when short > long, `:bearish` when short < long, else `:neutral`) |
| `:volume` | `volumes` or `volume` (20+ values) | `current`, `average`, `level` (`:high` > 1.5× average, `:low` < 0.5×, else `:normal`) |
| `:stochastic` | `stoch_k`, `stoch_d` | `k`, `d`, `zone` (`:oversold` < 20, `:overbought` > 80, else `:neutral`), `crossover` |
| `:bollinger` | `bb_upper`, `bb_lower`, `prices` (optional `bb_middle`) | `price`, `upper`, `lower`, `middle`, `position` (`:below`/`:above`/`:inside`) |

Trend direction compares the mean of the second half of the window with the first half (a move of more than 2% counts as up or down); short term uses the last 20 prices and medium term the last 50 (falling back to short term with fewer than 50).

Note that `:sma_crossover` reports which SMA is on top, not the moment they cross.

## DSL Keywords

- `on` - Assert condition (fact must exist with attributes). Attribute values may be literals or lambdas, e.g. `on :rsi, { value: ->(v) { v < 25 } }`
- `without` - Negated condition (fact must NOT exist)
- `perform` - Action to execute when rule fires (`execute` and `action` are aliases)

## Important Note

The examples on this page capture the knowledge base (`kb = strategy.kb`) and call `kb.assert` inside `perform` blocks, as the built-in rules do. Earlier `kbs` releases required this. With `kbs` 0.4.0 (the version in the current bundle) a bare `assert` inside `perform` is forwarded to the knowledge base, so it works too.

```ruby
# Captured knowledge base (as the built-in rules do)
kb = strategy.kb
strategy.add_rule :my_rule do
  on :rsi, { level: :oversold }
  perform { kb.assert(:signal, { action: :buy }) }
end

# Bare assert (kbs 0.4.0)
strategy.add_rule :my_other_rule do
  on :rsi, { level: :oversold }
  perform { assert(:signal, { action: :buy }) }
end
```

## Related

- [Strategy Generator](../advanced/strategy-generator.md) - Auto-generate rules
- [Genetic Programming](../genetic_programming.md) - Optimize rule parameters
