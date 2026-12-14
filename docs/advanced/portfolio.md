# Portfolio Management

## Overview

The Portfolio class tracks positions, calculates P&L, and manages commissions.
It is an in-memory object (it is what `SQA::Backtest` trades with); to keep
one, save it to the portfolio database explicitly (see
[Saving and Loading](#saving-and-loading)).

## Creating a Portfolio

```ruby
require 'sqa'

portfolio = SQA::Portfolio.new(
  initial_cash: 10_000,    # Starting capital
  commission: 1.0           # Commission per trade
)
```

## Basic Operations

### Buy Stock

```ruby
portfolio.buy('AAPL', shares: 10, price: 150.0)
# Deducts: (10 × $150) + $1 commission = $1,501

puts portfolio.cash                    # => 8499.0
puts portfolio.position('AAPL').shares # => 10
```

### Sell Stock

```ruby
portfolio.sell('AAPL', shares: 5, price: 160.0)
# Adds: (5 × $160) - $1 commission = $799

puts portfolio.cash                    # => 9298.0
puts portfolio.position('AAPL').shares # => 5
```

### Calculate Portfolio Value

```ruby
current_prices = {
  'AAPL' => 165.0,
  'GOOGL' => 2800.0
}

total_value = portfolio.value(current_prices)
# Cash + (positions × current prices); a position with no price in the
# hash is valued at its average cost
```

## Complete Example

```ruby
# Initialize
portfolio = SQA::Portfolio.new(initial_cash: 10_000)

# Buy multiple stocks
portfolio.buy('AAPL', shares: 10, price: 150.0)
portfolio.buy('GOOGL', shares: 2, price: 2750.0)

# Check positions
portfolio.positions.each do |ticker, pos|
  puts "#{ticker}: #{pos.shares} shares @ $#{pos.avg_cost}"
end
# AAPL: 10 shares @ $150.0
# GOOGL: 2 shares @ $2750.0

# Calculate current value
prices = { 'AAPL' => 160.0, 'GOOGL' => 2800.0 }
puts "Portfolio Value: $#{portfolio.value(prices)}"

# Sell some shares
portfolio.sell('AAPL', shares: 5, price: 160.0)

# View trade history
portfolio.trades.each do |trade|
  puts "#{trade.action} #{trade.shares} #{trade.ticker} @ $#{trade.price}"
end
```

## P&L Tracking

### Realized P&L
Profit/loss from closed positions (sold shares). `SQA::Portfolio` does not
keep a separate realized figure; work it out from the trades, or use
`profit_loss` for the whole portfolio.

```ruby
# Buy 10 shares @ $150
portfolio.buy('AAPL', shares: 10, price: 150.0)

# Sell 5 shares @ $160
portfolio.sell('AAPL', shares: 5, price: 160.0)

# Realized P&L: (160 - 150) × 5 = $50
# (minus 2 × $1 commission = $48)
```

### Unrealized P&L
Paper profit/loss on open positions.

```ruby
# Still holding 5 shares bought @ $150
# Current price: $165
pos = portfolio.position('AAPL')
pos.profit_loss(165.0)          # => 75.0
pos.profit_loss_percent(165.0)  # => 10.0

# Whole portfolio, against initial_cash
portfolio.profit_loss({ 'AAPL' => 165.0 })   # => 123.0
portfolio.total_return({ 'AAPL' => 165.0 })  # => 0.0123
```

## Portfolio Methods

| Method | Description |
|--------|-------------|
| `buy(ticker, shares:, price:, date: Date.today)` | Purchase shares; returns the `Trade` |
| `sell(ticker, shares:, price:, date: Date.today)` | Sell shares; returns the `Trade` |
| `value(current_prices = {})` | Calculate total portfolio value |
| `position(ticker)` | The `Position` (`shares`, `avg_cost`, `total_cost`) or `nil` |
| `positions` | Hash of ticker → `Position` |
| `trades` / `trade_history` | Array of `Trade` (`ticker`, `action`, `shares`, `price`, `date`, `total`, `commission`) |
| `cash` | Available cash balance |
| `profit_loss(prices)` / `profit_loss_percent(prices)` / `total_return(prices)` | P&L against `initial_cash` |
| `summary(prices)` | Hash of cash, value, P&L and trade counts |
| `save_to_csv(file)` / `save_trades_to_csv(file)` / `Portfolio.load_from_csv(file)` | CSV export/import of positions and trades |

A buy raises if cash cannot cover it plus commission; a sell raises if the
position does not hold enough shares. The commission is a flat fee per trade.

## Usage with Backtesting

```ruby
backtest = SQA::Backtest.new(
  stock: stock,
  strategy: SQA::Strategy::RSI,
  initial_capital: 10_000,
  commission: 1.0
)

results = backtest.run

puts "Final Value: $#{results.final_value}"
puts "Total Return: #{(results.total_return * 100).round(2)}%"
puts "Total Trades: #{results.total_trades}"

backtest.portfolio  # => the SQA::Portfolio the backtest traded with
```

## Saving and Loading

Portfolios persist in SQLite, in `portfolio.db` under `SQA.config.data_dir`
(file name from `SQA.config.portfolio_database_filename`). Nothing is saved
implicitly.

```ruby
store = SQA::Store.portfolio

# kind: 'real', 'simulated' (default) or 'watchlist'; replace: true overwrites
id = store.save_portfolio(portfolio, as: 'Paper Account')

restored = store.load_portfolio('Paper Account')
restored.cash       # => 9298.0
restored.positions  # => { "aapl" => #<struct ... shares=5.0, avg_cost=150.0 ...> }
```

The store keeps tickers in lower case. It can also record trades directly
(`create_portfolio`, `record_trade`, `watch`, `positions`, `trades`); see
`SQA::Store::Portfolio`.

## Advanced Features

### Position Sizing

```ruby
# Risk-based position sizing
current_price      = 150.0
stop_loss_distance = 7.50                   # $ per share to the stop
risk_per_trade = portfolio.cash * 0.02  # 2% risk
shares = (risk_per_trade / stop_loss_distance).to_i

portfolio.buy('AAPL', shares: shares, price: current_price)
```

### Diversification Check

```ruby
def check_diversification(portfolio, prices)
  total_value = portfolio.value(prices)
  
  portfolio.positions.each do |ticker, pos|
    position_value = pos.value(prices[ticker])
    percentage = (position_value / total_value) * 100
    
    puts "#{ticker}: #{percentage.round(2)}%"
    warn "⚠️  #{ticker} exceeds 20%" if percentage > 20
  end
end
```

## Related

- [Backtesting](backtesting.md) - Test strategies with portfolio tracking
- [Risk Management](risk-management.md) - Position sizing and risk metrics
- [Portfolio Optimizer](portfolio-optimizer.md) - Optimal asset allocation

