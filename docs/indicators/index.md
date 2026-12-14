# Technical Indicators

SQA provides access to 130+ technical indicators via the sqa-tai gem, which wraps the industry-standard TA-Lib library. SQA itself does not implement indicators; `SQAI` is an alias for `SQA::TAI`.

## Quick Reference

All indicators are available through the `SQAI` module. Inputs are Ruby Arrays ordered **oldest first** (index 0 is the oldest value, `.last` the newest):

```ruby
require 'sqa'

prices = [100, 102, 101, 103, 105, 104, 106, 108, 107, 109,
          111, 110, 112, 114, 113, 115, 117, 116, 118, 120]

# Simple Moving Average
sma = SQAI.sma(prices, period: 5)

# Relative Strength Index
rsi = SQAI.rsi(prices, period: 14)

# Bollinger Bands (returns 3 arrays: upper, middle, lower)
upper, middle, lower = SQAI.bbands(prices, period: 20)
```

A `period` larger than the number of prices raises `SQA::TAI::InvalidParameterError`.

## Indicator Categories

### Overlap Studies (Moving Averages)
- SMA - Simple Moving Average
- EMA - Exponential Moving Average
- WMA - Weighted Moving Average
- DEMA - Double Exponential Moving Average
- TEMA - Triple Exponential Moving Average
- T3 - Triple Exponential Moving Average (T3)
- MA - Moving Average (configurable type)
- BBANDS - Bollinger Bands

### Momentum Indicators
- RSI - Relative Strength Index
- STOCH - Stochastic Oscillator
- STOCHF - Stochastic Fast
- STOCHRSI - Stochastic RSI
- MACD - Moving Average Convergence Divergence
- MOM - Momentum
- ROC - Rate of Change
- CCI - Commodity Channel Index
- WILLR - Williams' %R

### Volatility Indicators
- ATR - Average True Range
- NATR - Normalized Average True Range
- TRANGE - True Range
- SAR - Parabolic SAR

(BBANDS - Bollinger Bands - is grouped with the overlap studies in sqa-tai.)

### Volume Indicators
- AD - Chaikin A/D Line
- ADOSC - Chaikin A/D Oscillator
- OBV - On Balance Volume

### See Individual Indicators

There is no per-indicator page in this guide. Use `SQAI.help`, which points to the [sqa-tai documentation](https://madbomber.github.io/sqa-tai/) for each indicator:

```ruby
puts SQAI.help(:bbands)                      # name, category and documentation URL
SQAI.help(category: :volatility_indicators)   # => { atr: "https://...", ... }
```

## Common Patterns

### Single-Value Indicators

```ruby
# Returns array of values
values = SQAI.rsi(prices, period: 14)
current_rsi = values.last
```

The result is shorter than the input: TA-Lib drops the warm-up bars instead of padding them with `nil`. For example, `SQAI.sma(prices, period: 20)` on 128 prices returns 109 values, and its last value lines up with the last price. Align by the end of the arrays, not the start.

### Multi-Value Indicators

```ruby
# MACD returns 3 arrays
macd_line, signal_line, histogram = SQAI.macd(prices)

# Bollinger Bands return 3 arrays
upper, middle, lower = SQAI.bbands(prices, period: 20)
```

### Indicators Requiring Multiple Inputs

```ruby
# ATR needs high, low, close
high = [105, 107, 106, 108]
low = [103, 104, 103, 105]
close = [104, 106, 105, 107]

atr = SQAI.atr(high, low, close, period: 3)
# => [3.0]
```

Unlike the single-price indicators, ATR does not raise when there are too few bars for the period; it returns an empty array (here `period: 14` would give `[]`). Price columns for these come from the DataFrame, e.g. `stock.df["high_price"].to_a`.

## Full Indicator List

To see all available indicators:

```ruby
SQAI.singleton_methods.sort
```

This lists every indicator (130+) in alphabetical order, along with the helper methods `available?`, `check_available!` and `help`.
