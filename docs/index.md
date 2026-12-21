# SQA - Stock Qualitative Analysis

<div style="display: flex; align-items: flex-start; gap: 2rem; margin-bottom: 2rem;">
  <div style="flex: 0 0 400px;">
    <img src="assets/images/sqa.jpg" alt="SQA - Stock Qualitative Analysis" style="width: 100%; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1);">
  </div>
  <div style="flex: 1;">
    <h2 style="margin-top: 0;">Key Features</h2>
    <ul>
      <li><strong>Pure-Ruby DataFrames</strong> - Immutable columnar tables, no native extension</li>
      <li><strong>150+ Technical Indicators</strong> - TA-Lib integration via sqa-tai</li>
      <li><strong>12 Trading Strategies</strong> - RSI, MACD, Bollinger Bands, and more</li>
      <li><strong>Portfolio Management</strong> - Track positions, P&L, commissions</li>
      <li><strong>Backtesting Framework</strong> - Comprehensive performance metrics</li>
      <li><strong>Real-Time Streaming</strong> - Live price data with callbacks</li>
      <li><strong>Strategy Generation</strong> - Discover patterns from profitable trades</li>
      <li><strong>Genetic Programming</strong> - Evolve optimal parameters</li>
      <li><strong>Risk Management</strong> - VaR, CVaR, position sizing</li>
      <li><strong>Pattern Matching</strong> - Find similar historical patterns</li>
    </ul>
  </div>
</div>

---

## Welcome to SQA

**SQA (Stock Qualitative Analysis)** is an educational Ruby library designed for stock market technical analysis and trading strategy development. Built on a pure-Ruby columnar DataFrame and a local SQLite price store, and integrated with TA-Lib, SQA provides a comprehensive toolkit for analyzing historical stock data, implementing trading strategies, and backtesting your ideas.

!!! warning "Educational Purpose Only"
    SQA is designed for **educational purposes** only. It should not be used for actual trading without extensive testing and professional financial advice. Trading stocks involves substantial risk of loss.

## Why SQA?

### :zap: Simple, Local, Fast Enough
- **Pure-Ruby DataFrames**: Immutable columnar tables with no native extension to compile
- **SQLite Price Store**: Daily bars cached in `sqa.db` so only new bars are fetched
- **TA-Lib Integration**: Access to 150+ battle-tested technical indicators via the `sqa-tai` gem
- **Efficient Algorithms**: Optimized for large historical datasets

### :toolbox: Comprehensive Feature Set
- **12 Trading Strategies**: From simple moving averages to rule-based (KBS) inference
- **Portfolio Management**: Track positions, calculate P&L, manage commissions
- **Backtesting Framework**: Simulate strategies with comprehensive performance metrics
- **Real-Time Streaming**: Process live price data with callback support
- **Strategy Generation**: Reverse-engineer profitable trades to discover patterns
- **Genetic Programming**: Evolve optimal strategy parameters

### :mortar_board: Educational Focus
- **Clear Documentation**: Extensive guides and examples
- **Transparent Algorithms**: Understand how each indicator and strategy works
- **Modular Design**: Learn by building custom strategies
- **Risk Disclaimers**: Honest about limitations and risks

## Quick Example

```ruby
require 'sqa'

# Initialize SQA
SQA.init

# Load stock data
stock = SQA::Stock.new(ticker: 'AAPL')

# Get price data
prices = stock.df["adj_close_price"].to_a

# Calculate RSI indicator
rsi = SQAI.rsi(prices, period: 14)

# Execute RSI trading strategy
require 'ostruct'
vector = OpenStruct.new(rsi: { trend: rsi.last < 30 ? :over_sold : :over_bought })
signal = SQA::Strategy::RSI.trade(vector)  # => :buy, :sell, or :hold

# Backtest the strategy
backtest = SQA::Backtest.new(
  stock: stock,
  strategy: SQA::Strategy::RSI,
  initial_capital: 10_000
)
results = backtest.run

puts "Total Return: #{(results.total_return * 100).round(2)}%"
puts "Sharpe Ratio: #{results.sharpe_ratio}"
puts "Max Drawdown: #{(results.max_drawdown * 100).round(2)}%"
```

## Core Features

### Data Management
- **Multiple Data Sources**: Alpaca (default), FMP, Yahoo Finance and Alpha Vantage (automatic fallbacks), legacy CSV imports
- **SQLite Persistence**: Prices and metadata in `sqa.db`, portfolios in `portfolio.db`
- **Pure-Ruby DataFrames**: Column-oriented time series data manipulation
- **Automatic Updates**: Only bars newer than the stored ones are fetched

### Technical Analysis
- **150+ Indicators**: SMA, EMA, RSI, MACD, Bollinger Bands, Stochastic, ADX, ATR, and more
- **Custom Calculations**: Build your own indicators
- **Trend Detection**: Identify market conditions automatically

### Trading Strategies
- **Built-in Strategies**: RSI, MACD, Bollinger Bands, Moving Average crossovers, Volume Breakout
- **Strategy Framework**: Plugin architecture for custom strategies
- **Consensus Approach**: Combine multiple strategies
- **Rule-Based (KBS)**: RETE-based forward-chaining inference engine

### Advanced Analytics
- **Portfolio Tracking**: Monitor positions, P&L, commissions
- **Backtesting**: Historical simulation with performance metrics
- **Strategy Generator**: Mine patterns from profitable trades
- **Genetic Programming**: Evolutionary parameter optimization
- **FPOP Analysis**: Future Period of Performance calculations
- **Real-Time Streaming**: Process live data with event callbacks
- **Strategy Lab**: Stress-test a strategy with next-open fills, permutation tests, parameter scans and walk-forward validation (`SQA::Lab`)

## Architecture

![SQA Architecture](assets/images/architecture.svg)

## Getting Started

Ready to dive in? Check out our guides:

- **[Installation Guide](getting-started/installation.md)** - Get SQA up and running
- **[Quick Start](getting-started/quick-start.md)** - Your first analysis in minutes

## Key Resources

### For Beginners
- [Core Concepts](concepts/index.md) - Understand the fundamentals
- [Technical Indicators](indicators/index.md) - Learn about indicators
- [Trading Strategies](strategies/index.md) - Explore built-in strategies

### For Advanced Users
- [Portfolio Management](advanced/portfolio.md) - Track your trades
- [Backtesting](advanced/backtesting.md) - Test strategies historically
- [Strategy Generator](advanced/strategy-generator.md) - Discover patterns
- [Genetic Programming](genetic_programming.md) - Optimize parameters

### Reference
- [API Documentation](api/index.md) - Complete API reference
- [Data Sources](data-sources/index.md) - Working with data
- [Terms of Use](terms_of_use.md) - Important legal information

## Demo Application

Want to see SQA in action? Check out the **[sqa_demo-sinatra](https://github.com/MadBomber/sqa_demo-sinatra)** gem - a web-based demonstration application that provides a visual interface for exploring stock analysis, technical indicators, and trading strategies.

## Community & Support

- **GitHub**: [github.com/madbomber/sqa](https://github.com/madbomber/sqa)
- **RubyGems**: [rubygems.org/gems/sqa](https://rubygems.org/gems/sqa)
- **Demo App**: [sqa_demo-sinatra](https://github.com/MadBomber/sqa_demo-sinatra) - Web-based SQA demonstration
- **Issues**: Report bugs or request features on [GitHub Issues](https://github.com/madbomber/sqa/issues)

## License

SQA is released under the MIT License. See the [LICENSE](https://github.com/madbomber/sqa/blob/main/LICENSE.txt) file for details.

---

<p align="center">
  <strong>Remember: The House Always Wins</strong><br>
  <em>Trade responsibly. Never risk more than you can afford to lose.</em>
</p>
