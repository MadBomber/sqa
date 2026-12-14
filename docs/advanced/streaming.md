# Real-Time Streaming

## Overview

Process live price data with event callbacks and multi-strategy consensus for real-time trading signals.

## Quick Start

```ruby
require 'sqa'

# Create stream
stream = SQA::Stream.new(
  ticker: 'AAPL',
  strategies: [SQA::Strategy::RSI, SQA::Strategy::MACD],
  window_size: 50
)

# Register callback
stream.on_signal do |signal, data|
  puts "#{data[:timestamp]}: Signal = #{signal}"
  puts "Price: #{data[:price]}"
  puts "Votes: #{data[:strategies_vote]}"   # e.g. { buy: 2, hold: 1 }

  # Execute trade, send alert, log data, etc.
  execute_trade(signal, data) if signal != :hold
end

# Start receiving updates (volume, high, low and timestamp are optional)
stream.update(price: 150.25, volume: 1_000_000)
stream.update(price: 150.50, volume: 1_200_000)
```

`on_signal` fires only when the consensus signal **changes** (it starts at
`:hold`), and only once the window holds at least 30 prices. The callback
receives the consensus signal and a Hash with `:signal`, `:price`,
`:timestamp` and `:strategies_vote` (a tally of the individual signals).

## Features

### Rolling Window
Maintains recent price/volume history. Strategies run only once the window
holds `SQA::Stream::MIN_DATA_POINTS` (30) prices, so a smaller `window_size`
raises `ArgumentError`:

```ruby
stream = SQA::Stream.new(
  ticker: 'AAPL',
  window_size: 50  # Keep last 50 data points
)

# Automatically manages memory
1000.times do |i|
  stream.update(price: 100 + rand, volume: 1000000)
  # Only keeps most recent 50 points
end
```

### On-the-Fly Indicators
On every update the strategies receive an `OpenStruct` vector built from the
rolling window: `prices`, `volumes`, `highs`, `lows`, `current_price`, and the
indicator series `rsi` (14), `sma` (20), `ema` (20), `macd`, `stoch_k`,
`stoch_d`, `bb_upper`, `bb_middle` and `bb_lower` (`nil` when one cannot be
computed yet).

You can also ask for any SQAI indicator over the window; results are cached
until the next update:

```ruby
stream.indicator(:rsi, period: 14).last
stream.indicator(:sma, period: 20).last
```

### Multiple Strategies
Runs every strategy on each update, one after another (a strategy that
raises counts as `:hold`):

```ruby
stream = SQA::Stream.new(
  ticker: 'AAPL',
  strategies: [
    SQA::Strategy::RSI,
    SQA::Strategy::MACD,
    SQA::Strategy::BollingerBands
  ]
)

# All strategies execute on each update
stream.update(price: 150.0, volume: 1_000_000)
# Each strategy generates independent signal

# Strategies are classes responding to .trade, or callables taking the vector
stream.add_strategy(->(vector) { vector.current_price > 200 ? :sell : :hold })
```

### Signal Aggregation
The signal passed to `on_signal` is the majority vote: `:buy` or `:sell` only
when it has more votes than each of the other two signals, otherwise `:hold`.
To apply your own rule, use the vote tally:

```ruby
stream.on_signal do |signal, data|
  # data[:strategies_vote] = { buy: 2, hold: 1 }
  votes = data[:strategies_vote]

  # Count votes
  buy_votes = votes.fetch(:buy, 0)
  sell_votes = votes.fetch(:sell, 0)

  # Consensus decision
  if buy_votes >= 2
    execute_buy(data[:price])
  elsif sell_votes >= 2
    execute_sell(data[:price])
  end
end
```

Because the callback only runs when the consensus changes, it does not see
every change in the tally.

### Other Methods

```ruby
stream.on_update { |data| puts "#{data[:price]} (#{data[:count]} updates)" }  # every update
stream.current_signal      # last consensus signal
stream.recent_prices(10)   # last 10 prices (also recent_volumes)
stream.stats               # ticker, updates, buffer_size, price_range, last_signal, ...
stream.reset               # clear all buffered data
```

## Complete Example

```ruby
# Initialize stream
stream = SQA::Stream.new(
  ticker: 'AAPL',
  strategies: [
    SQA::Strategy::RSI,
    SQA::Strategy::MACD
  ],
  window_size: 100
)

# Track performance
trades = []

# Register callbacks
stream.on_signal do |consensus, data|
  if consensus == :buy
    trades << {
      action: :buy,
      price: data[:price],
      time: Time.now
    }
    send_alert("BUY signal at $#{data[:price]}")
  elsif consensus == :sell
    trades << {
      action: :sell,
      price: data[:price],
      time: Time.now
    }
    send_alert("SELL signal at $#{data[:price]}")
  end
end

# Simulate live data feed
loop do
  # Get current price from API/feed
  current_data = fetch_live_data('AAPL')
  
  stream.update(
    price: current_data[:price],
    volume: current_data[:volume]
  )
  
  sleep 60  # Update every minute
end
```

## Integration Examples

### With WebSocket Feed

```ruby
require 'faye/websocket'
require 'eventmachine'

EM.run do
  ws = Faye::WebSocket::Client.new('wss://stream.example.com')
  
  ws.on :message do |event|
    data = JSON.parse(event.data)
    stream.update(
      price: data['price'],
      volume: data['volume']
    )
  end
end
```

### With REST API Polling

```ruby
require 'faraday'

loop do
  response = Faraday.get("https://api.example.com/quote/AAPL")
  data = JSON.parse(response.body)
  
  stream.update(
    price: data['lastPrice'],
    volume: data['volume']
  )
  
  sleep 10
end
```

## Best Practices

1. **Error Handling**: Wrap callbacks in begin/rescue
2. **Performance**: Limit callback complexity
3. **Memory**: Use appropriate window_size
4. **Validation**: Verify data before processing
5. **Logging**: Track all signals and actions

## Related

- [Portfolio Management](portfolio.md) - Execute trades from signals
- [Backtesting](backtesting.md) - Test strategies before going live
- [Risk Management](risk-management.md) - Position sizing for live trading

