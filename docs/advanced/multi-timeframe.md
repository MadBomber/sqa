# Multi-Timeframe Analysis

Analyze multiple timeframes simultaneously for better trade timing.

## Setup

```ruby
mta = SQA::MultiTimeframe.new(stock: stock)
```

The daily bars are resampled by bar count: each weekly bar is the last
adjusted close of 5 daily bars and each monthly bar the last of 21 (volume is
summed). `mta.timeframes` holds the `:daily`, `:weekly` and `:monthly` tables.

## Trend Alignment

Each timeframe's trend compares its latest price with the mean of its last
`lookback` prices (default 20): more than 2% above is `:up`, more than 2%
below is `:down`, otherwise `:sideways`.

```ruby
alignment = mta.trend_alignment

# {
#   daily: :up,
#   weekly: :up,
#   monthly: :up,
#   aligned: true,
#   direction: :bullish
# }

if alignment[:aligned] && alignment[:direction] == :bullish
  puts "Strong uptrend across all timeframes"
end
```

## Multi-Timeframe Signal

```ruby
# Higher timeframe = trend, lower timeframe = timing
signal = mta.signal(
  strategy_class: SQA::Strategy::RSI,
  higher_timeframe: :weekly,   # Trend filter
  lower_timeframe: :daily      # Entry timing
)

# Only takes trades aligned with higher timeframe trend
```

The higher timeframe's trend is `:up` when its latest price is above the mean
of its last 10 prices, else `:down`. A `:buy` from the strategy passes only in
an up trend and a `:sell` only in a down trend; everything else is `:hold`.

To see every timeframe's signal at once:

```ruby
mta.confirmation(strategy_class: SQA::Strategy::RSI)
# => { signals: { daily: :hold, weekly: :hold, monthly: :hold },
#      confirmed: false, consensus: :hold }   # 2+ agreeing signals confirm
```

## Support/Resistance

```ruby
# Find levels that appear across multiple timeframes
levels = mta.support_resistance(tolerance: 0.02)
# => { support: [...], resistance: [...], current_price: 338.65 }

# Each list is sorted strongest (most occurrences) first
levels[:support].each do |level|
  puts "Strong level at #{level[:price]}"
  puts "  Appears in: #{level[:timeframes].join(', ')} (#{level[:count]}x)"
end
```

## Divergence Detection

`detect_divergence` compares the direction of price and RSI(14) over the last
10 bars on each timeframe. A timeframe is left out when it has too few bars
for that comparison.

```ruby
# Price rises but RSI falls (bearish), or the reverse (bullish)
divergence = mta.detect_divergence
# => { daily: :no_divergence, weekly: :bearish_divergence }

if divergence[:daily] == :bearish_divergence
  puts "Bearish divergence detected - potential reversal"
end
```

## Indicators per Timeframe

```ruby
# :sma, :ema, :rsi or :macd; options pass through to SQAI
sma = mta.indicators(indicator: :sma, period: 5)
sma[:weekly].last
```

