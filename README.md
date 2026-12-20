<div align="center">
  <h1>SQA - Stock Qualitative Analysis</h1>

  <p>A Ruby library for technical analysis of stock market data, trading strategies, and portfolio optimization.<br/>
      Core library of the <a href="https://github.com/MadBomber/sqa">SQA</a> (Stock Qualitative Analysis) ecosystem.</p>
</div>

<table>
<tr>
<td width="30%" valign="middle" align="center">
    <img src="docs/assets/images/sqa.jpg" alt="Ruby Turns Information into Knowledge" width="80%">
  <br/>
  <a href="https://www.youtube.com/watch?v=VqomZQMZQCQ">
    <img src="https://img.shields.io/badge/Badge-We%20don't%20need%20no%20stinkin'%20badges!-red" alt="Badges?">
  </a>
</td>
<td width="70%" valign="top">

**⚠️ WARNING:** This is a learning tool, not production software. DO NOT use this library when real money is at stake. The BUY/SELL signals it generates should not be taken seriously. If you lose your shirt playing in the stock market, don't come crying to me. Playing in the market is like playing in the street - you're going to get run over.

## Features

### Core Capabilities
- **DataFrames** - Pure-Ruby columnar data structures for time series financial data
- **150+ Technical Indicators** - Via the separate [`sqa-tai`](https://github.com/MadBomber/sqa-tai) gem (TA-Lib wrapper)
- **Trading Strategies** - Framework for building and testing trading strategies
- **Multiple Data Sources** - Alpaca (default), with automatic fallback to FMP, Yahoo Finance and then Alpha Vantage
- **SQLite Persistence** - Price history and stock metadata in `sqa.db`, portfolios and trades in `portfolio.db`
- **Stock Management** - Track stocks with historical prices and company metadata
- **Statistical Analysis** - Comprehensive statistics on price data
- **Ticker Validation** - Validate stock symbols against market exchanges
- **Interactive Console** - IRB console for experimentation (`sqa-console`)
- **CLI Tools** - Command-line interface via the separate [`sqa-cli`](https://github.com/MadBomber/sqa-cli) gem

### Advanced Features
- **Portfolio Management** - Track positions, trades, P&L with commission support
- **Backtesting Framework** - Simulate trading strategies with comprehensive performance metrics
- **Strategy Generator** - Reverse-engineer profitable trades to discover indicator patterns
- **Genetic Programming** - Evolve optimal strategy parameters through natural selection
- **Knowledge-Based Strategy (KBS)** - RETE-based forward-chaining inference for complex trading rules
- **Real-Time Streaming** - Event-driven live price processing with on-the-fly signal generation
- **FPL Analysis** - Future Period Loss/Profit analysis with risk metrics and directional classification
- **Market Regime Detection** - Identify bull/bear/sideways markets with volatility and strength metrics
- **Seasonal Analysis** - Discover calendar-dependent patterns (monthly/quarterly performance)
- **Sector Analysis** - Multi-stock pattern discovery with KBS blackboards per sector
- **Walk-Forward Validation** - Time-series cross-validation to prevent pattern overfitting
- **Pattern Context System** - Context-aware patterns that know when/where they're valid
- **Strategy Lab** - Validated backtests (look-ahead check, permutation test, parameter plateau, walk-forward) with a PASS/CAUTION/FAIL verdict
- **Risk Management** - VaR, CVaR, position sizing, Sharpe/Sortino/Calmar ratios, Monte Carlo simulation
- **Portfolio Optimization** - Maximum Sharpe, minimum variance, risk parity, efficient frontier, rebalancing
- **Ensemble Strategies** - Combine strategies by voting, weighting, or rotation
- **Multi-Timeframe Analysis** - Daily/weekly/monthly trend alignment and support/resistance
- **Pattern Matching** - Similar-pattern search, forecasting, and chart pattern detection

</td>
</tr>
</table>

<!-- Tocer[start]: Auto-generated, don't remove. -->

## Table of Contents

  - [Features](#features)
  - [Installation](#installation)
  - [Configuration](#configuration)
    - [Data Directory](#data-directory)
    - [API Keys](#api-keys)
  - [Usage](#usage)
    - [Working with Stocks](#working-with-stocks)
    - [DataFrame Operations](#dataframe-operations)
    - [Technical Indicators](#technical-indicators)
    - [Trading Strategies](#trading-strategies)
    - [Statistics](#statistics)
  - [Interactive Console](#interactive-console)
  - [Architecture](#architecture)
  - [Data Sources](#data-sources)
    - [Alpaca](#alpaca--default)
    - [FMP (Financial Modeling Prep)](#fmp-financial-modeling-prep--fallback)
    - [Yahoo Finance](#yahoo-finance--fallback)
    - [Alpha Vantage](#alpha-vantage--fallback)
  - [Contributing](#contributing)
  - [License](#license)

<!-- Tocer[finish]: Auto-generated, don't remove. -->
## Installation

SQA requires Ruby 4.0 or newer and the [TA-Lib](https://ta-lib.org/) C library,
which the `sqa-tai` indicator gem wraps:

```bash
brew install ta-lib   # macOS; see ta-lib.org for other platforms
```

Install the gem:

```bash
gem install sqa
```

This will automatically install the `sqa-tai` gem (technical indicators) as a dependency.

Or add to your `Gemfile`:

```ruby
gem 'sqa'
```

Then run:

```bash
bundle install
```

For command-line tools, install the separate CLI gem:

```bash
gem install sqa-cli
```

## Configuration

### Data Directory

SQA keeps its data in two SQLite databases inside a data directory (`~/sqa_data/` by default):

- **`sqa.db`** - stock metadata, daily price history, and the ticker list. All of it
  can be re-fetched, so the file is disposable: delete it and the next run refills it.
- **`portfolio.db`** - portfolios, trades, and positions you choose to save.

The directory and both databases are created automatically on first use.

```ruby
require 'sqa'

# Initialize with default configuration
SQA.init

# Or specify a custom data directory
SQA.config.data_dir = File.expand_path('~/Documents/my_stock_data')
```

Settings can also come from `~/.config/sqa/sqa.yml`, `./config/sqa.yml`, or
`SQA_*` environment variables (e.g. `SQA_DATA_DIR`). Later sources win:
bundled defaults < user config < project config < environment < values set in code.

Set `SQA.config.lazy_update = true` to work only from stored prices and never
ask a data source for newer bars of a ticker that is already in `sqa.db`.

### API Keys

By default SQA fetches price data from **Alpaca** and automatically falls back
to **FMP (Financial Modeling Prep)**, then **Yahoo Finance** (no key required),
then **Alpha Vantage**, if Alpaca fails or has no keys.

Sign up for Alpaca's free Basic plan at [https://app.alpaca.markets/signup](https://app.alpaca.markets/signup)
(a paper-trading account is enough), generate keys from the dashboard's
**API Keys** panel, and set:

```bash
export APCA_API_KEY_ID="your_key_id"
export APCA_API_SECRET_KEY="your_secret_key"
```

The free plan gives full-market daily bars back to 2016 for any listed symbol.

**FMP (optional fallback).** Get a free key from
[https://site.financialmodelingprep.com/](https://site.financialmodelingprep.com/):

```bash
export FMP_API_KEY="your_api_key_here"
```

FMP's free tier allows ~250 requests/day and up to ~5 years of daily history,
but refuses many symbols (HTTP 402).

**Alpha Vantage (optional).** To use `source: :alpha_vantage`, get a free key
from [https://www.alphavantage.co/](https://www.alphavantage.co/):

```bash
export AV_API_KEY="your_api_key_here"
# or
export ALPHAVANTAGE_API_KEY="your_api_key_here"
```

Alpha Vantage's free tier allows only 25 requests/day, and full history is now
a premium-only feature (free keys fall back to ~100 trading days).

**Yahoo Finance** needs no key. If Yahoo IP-rate-limits the crumb endpoint,
set `YF_COOKIE` / `YF_CRUMB` (from a browser session) to bypass the handshake.

## Usage

### Working with Stocks

```ruby
require 'sqa'

# Initialize SQA
SQA.init

# Create or load a stock. Prices already in sqa.db are read from there;
# otherwise they are fetched (Alpaca by default, falling back to FMP, Yahoo
# Finance, then Alpha Vantage) and stored.
aapl = SQA::Stock.new(ticker: 'AAPL')
#=> aapl with 1207 data points from 2019-01-02 to 2023-10-17

# Access the DataFrame
aapl.df
#=> SQA::DataFrame (wraps SQA::DataFrame::Table)

# Get column names
aapl.df.columns
#=> ["timestamp", "open_price", "high_price", "low_price", "close_price", "adj_close_price", "volume"]

# Access price data
aapl.df["adj_close_price"]
#=> SQA::DataFrame::Series with all adjusted closing prices

# Get recent prices
prices = aapl.df["adj_close_price"].to_a
prices.last(5)
#=> [179.8, 180.71, 178.85, 178.72, 177.15]

# Access company metadata
aapl.name
#=> "Apple Inc."

aapl.exchange
#=> "NASDAQ"

aapl.overview
#=> Hash with detailed company information
```

### DataFrame Operations

SQA::DataFrame is a wrapper around a pure-Ruby columnar table:

```ruby
require 'sqa'

# Create from hash
data = {
  timestamp: ['2023-01-01', '2023-01-02', '2023-01-03'],
  price: [100.0, 101.5, 99.8]
}
df = SQA::DataFrame.new(data)

# Load from CSV
df = SQA::DataFrame.load(source: 'aapl.csv')

# Basic operations
df.size        # Number of rows
df.ncols       # Number of columns
df.to_h        # Convert to hash
df.to_csv('output.csv')  # Save to CSV

# Access the underlying table
df.data        # SQA::DataFrame::Table
```

### Technical Indicators

All technical indicators are provided by the separate [`sqa-tai`](https://github.com/MadBomber/sqa-tai) gem, which wraps the industry-standard TA-Lib library. `sqa-tai` is installed automatically as a dependency of `sqa`; the TA-Lib C library itself must be installed separately (see [Installation](#installation)). Price arrays must be oldest-first, which is the order `df["col"].to_a` returns.

```ruby
require 'sqa'

prices = [100, 102, 105, 103, 107, 110, 108, 112, 115, 113]

# Simple Moving Average
sma = SQAI.sma(prices, period: 5)
#=> [103.4, 105.4, 106.6, 108.0, 110.4, 111.6]

# Relative Strength Index (needs more than `period` prices)
rsi = SQAI.rsi(prices, period: 5)
#=> [85.7, 72.7, 80.2, 84.3, 72.0] (rounded)

# Exponential Moving Average
ema = SQAI.ema(prices, period: 5)
#=> [103.4, 105.6, 106.4, 108.3, 110.5, 111.3] (rounded)

# Bollinger Bands (returns upper, middle, lower)
upper, middle, lower = SQAI.bbands(prices, period: 5)

# MACD (needs at least slow_period + signal_period - 1 = 34 prices;
# with the 10 prices above it returns empty arrays)
macd, signal, histogram = SQAI.macd(prices, fast_period: 12, slow_period: 26, signal_period: 9)

# Many more indicators available!
# See: https://github.com/MadBomber/sqa-tai
```

**Available Indicators:** SMA, EMA, WMA, RSI, MACD, Bollinger Bands, Stochastic, ADX, ATR, CCI, Williams %R, ROC, Momentum, and 140+ more via TA-Lib.

### Trading Strategies

Build and test trading strategies:

```ruby
require 'sqa'
require 'ostruct'

SQA.init
aapl = SQA::Stock.new(ticker: 'AAPL')

# Every built-in strategy class is loaded by `require 'sqa'`.
# A Strategy holds the ones you add (it starts empty).
strategies = SQA::Strategy.new
strategies.add SQA::Strategy::RSI
strategies.add SQA::Strategy::SMA
strategies.add SQA::Strategy::EMA

# Prepare data for strategy execution
prices = aapl.df["adj_close_price"].to_a
rsi_value = SQAI.rsi(prices, period: 14).last

vector = OpenStruct.new
vector.rsi = rsi_value
vector.prices = prices

# Execute strategies
results = strategies.execute(vector)
#=> [:hold, :buy, :hold]  # One result per strategy

# Built-in strategies:
# - SQA::Strategy::RSI - Based on Relative Strength Index
# - SQA::Strategy::SMA - Simple Moving Average crossover
# - SQA::Strategy::EMA - Exponential Moving Average crossover
# - SQA::Strategy::MACD - MACD crossover strategy
# - SQA::Strategy::BollingerBands - Bollinger Bands bounce strategy
# - SQA::Strategy::Stochastic - Stochastic oscillator strategy
# - SQA::Strategy::VolumeBreakout - Volume-based breakout strategy
# - SQA::Strategy::MR - Mean Reversion
# - SQA::Strategy::MP - Market Profile
# - SQA::Strategy::KBS - Knowledge-based RETE strategy (advanced)
# - SQA::Strategy::Random - Random signal generator (for testing)
# - SQA::Strategy::Consensus - Combines multiple strategies
```

### Statistics

Comprehensive statistical analysis on price data (via `lite-statistics` gem):

```ruby
require 'sqa'

prices = [179.8, 180.71, 178.85, 178.72, 177.15]

stats = prices.summary
#=> {
#     max: 180.71,
#     min: 177.15,
#     mean: 179.046,
#     median: 178.85,
#     mode: nil,
#     range: 3.56,
#     sample_standard_deviation: 1.19,
#     sample_variance: 1.42,
#     ...
#   }
```

### Portfolio Management

Track positions, trades, and P&L:

```ruby
require 'sqa'

# Create portfolio with initial cash and commission
portfolio = SQA::Portfolio.new(initial_cash: 10_000.0, commission: 1.0)

# Buy stock
portfolio.buy('AAPL', shares: 10, price: 150.0, date: Date.today)

# Sell stock
portfolio.sell('AAPL', shares: 5, price: 160.0, date: Date.today)

# Check portfolio value
current_prices = { 'AAPL' => 165.0 }
portfolio.value(current_prices)
#=> Total portfolio value

# Calculate profit/loss
portfolio.profit_loss(current_prices)
#=> P&L amount

# View summary
portfolio.summary
#=> { initial_cash: 10000.0, current_cash: 9298.0, positions_count: 1, total_trades: 2, ... }

# Save positions to CSV
portfolio.save_to_csv('my_portfolio.csv')

# Save trade history to CSV
portfolio.save_trades_to_csv('my_trades.csv')

# Load positions from CSV into a new portfolio
# (positions only: cash starts at 0 and trade history is not restored)
portfolio = SQA::Portfolio.load_from_csv('my_portfolio.csv')
```

A `SQA::Portfolio` lives in memory only. To keep one (cash, positions, and trade
history), save it to `portfolio.db` explicitly:

```ruby
SQA.init
SQA::Store.portfolio.save_portfolio(portfolio, as: 'Paper Trading')
# (pass replace: true to overwrite an existing portfolio of that name)

portfolio = SQA::Store.portfolio.load_portfolio('Paper Trading')
```

### Backtesting

Simulate trading strategies against historical data:

```ruby
require 'sqa'

SQA.init
stock = SQA::Stock.new(ticker: 'AAPL')

# Create backtest
backtest = SQA::Backtest.new(
  stock: stock,
  strategy: SQA::Strategy::RSI,
  initial_capital: 10_000.0,
  commission: 1.0
)

# Run backtest
results = backtest.run

# View comprehensive metrics (returns, drawdown, and win rate are fractions)
puts "Total Return: #{(results.total_return * 100).round(2)}%"
puts "Annualized Return: #{(results.annualized_return * 100).round(2)}%"
puts "Sharpe Ratio: #{results.sharpe_ratio.round(2)}"
puts "Max Drawdown: #{(results.max_drawdown * 100).round(2)}%"
puts "Total Trades: #{results.total_trades}"
puts "Win Rate: #{(results.win_rate * 100).round(2)}%"
puts "Profit Factor: #{results.profit_factor.round(2)}"

# Access equity curve for charting (on the backtest, not the results)
backtest.equity_curve  #=> Array of { date:, value:, price: } hashes over time
```

### Strategy Generator

Reverse-engineer profitable trades to discover winning patterns:

```ruby
require 'sqa'

SQA.init
stock = SQA::Stock.new(ticker: 'AAPL')

# Create strategy generator
generator = SQA::StrategyGenerator.new(
  stock: stock,
  min_gain_percent: 10.0,    # Find trades with ≥10% gain
  fpop: 10                   # Within the next 10 periods
)

# Discover patterns
patterns = generator.discover_patterns(min_pattern_frequency: 3)

# Print discovered patterns
generator.print_patterns(max_patterns: 10)
#=> Pattern #1:
#=>   Frequency: 15 occurrences
#=>   Average Gain: 12.5%
#=>   Average Holding: 8.3 days
#=>   Success Rate: 75.0%
#=>   Conditions:
#=>     - rsi: oversold
#=>     - macd_crossover: bullish
#=>     - volume: high

# Generate strategy from top pattern
strategy = generator.generate_strategy(pattern_index: 0, strategy_type: :class)

# Backtest the discovered strategy
backtest = SQA::Backtest.new(stock: stock, strategy: strategy)
results = backtest.run

# Export patterns to CSV
generator.export_patterns('/tmp/patterns.csv')
```

### Genetic Programming

Evolve optimal strategy parameters through natural selection:

```ruby
require 'sqa'

SQA.init
stock = SQA::Stock.new(ticker: 'AAPL')

# Create genetic program
gp = SQA::GeneticProgram.new(
  stock: stock,
  population_size: 50,
  generations: 100,
  mutation_rate: 0.15
)

# Define parameter space to explore
gp.define_genes(
  rsi_period: (7..30).to_a,
  buy_threshold: (20..40).to_a,
  sell_threshold: (60..80).to_a
)

# Define fitness function (backtest performance)
gp.fitness do |genes|
  period = genes[:rsi_period]

  # A lambda strategy: Backtest calls it with the price history up to each day
  strategy = lambda do |prices|
    rsi = SQAI.rsi(prices.last(period * 3), period: period).last if prices.size > period
    if rsi.nil?                       then :hold
    elsif rsi < genes[:buy_threshold]  then :buy
    elsif rsi > genes[:sell_threshold] then :sell
    else :hold
    end
  end

  # Backtest and return total return as fitness
  backtest = SQA::Backtest.new(stock: stock, strategy: strategy)
  backtest.run.total_return
end

# Evolve!
best = gp.evolve

puts "Best Parameters:"
puts "  RSI Period: #{best.genes[:rsi_period]}"
puts "  Buy Threshold: #{best.genes[:buy_threshold]}"
puts "  Sell Threshold: #{best.genes[:sell_threshold]}"
puts "  Fitness: #{(best.fitness * 100).round(2)}%"

# View evolution history
gp.history.each do |gen|
  puts "Gen #{gen[:generation]}: Best=#{(gen[:best_fitness] * 100).round(2)}%"
end
```

### Knowledge-Based Strategy (KBS)

Build sophisticated rule-based systems with RETE forward chaining:

```ruby
require 'sqa'
require 'ostruct'

SQA.init
stock  = SQA::Stock.new(ticker: 'AAPL')
prices = stock.df["adj_close_price"].to_a

# Create KBS strategy
strategy = SQA::Strategy::KBS.new(load_defaults: false)

# Capture the knowledge base for use inside perform blocks
kb = strategy.kb

# Define custom trading rules
strategy.add_rule :golden_opportunity do
  desc "Perfect storm: Multiple bullish indicators align"

  # Multiple conditions
  on :rsi, { level: :oversold }
  on :macd, { crossover: :bullish }
  on :stochastic, { zone: :oversold, crossover: :bullish }
  on :trend, { short_term: :up, strength: :strong }
  on :volume, { level: :high }

  # Negation: Don't buy if overbought elsewhere
  without :rsi, { level: :overbought }

  # Action (use kb.assert; a bare assert is not available here)
  perform do
    kb.assert(:signal, { action: :buy, confidence: :high })
  end
end

# Facts are asserted from the vector's fields: rsi, macd, prices (trend),
# volume/volumes, stoch_k + stoch_d, sma_short + sma_long, bb_upper + bb_lower
vector = OpenStruct.new(
  prices: prices,
  rsi:    SQAI.rsi(prices, period: 14),
  macd:   SQAI.macd(prices)
)

# Execute strategy
signal = strategy.execute(vector)
#=> :buy or :sell or :hold

# Use with backtesting: the class (default rules) or your own instance
backtest = SQA::Backtest.new(
  stock: stock,
  strategy: SQA::Strategy::KBS,   # or: strategy
  initial_capital: 10_000.0
)
results = backtest.run
```

### Real-Time Streaming

Process live stock prices and generate on-the-fly trading signals:

```ruby
require 'sqa'

# Create stream processor
stream = SQA::Stream.new(
  ticker: 'AAPL',
  window_size: 100,
  strategies: [
    SQA::Strategy::RSI,
    SQA::Strategy::MACD,
    SQA::Strategy::BollingerBands
  ]
)

# Register signal callback. Strategies run once the window holds 30 prices,
# and the callback fires only when the consensus signal changes.
stream.on_signal do |signal, data|
  puts "🔔 SIGNAL: #{signal.upcase}"
  puts "   Price: $#{data[:price]}"
  puts "   Consensus: #{data[:strategies_vote]}"

  # Execute trade, send alert, etc. (execute_trade is your own method)
  execute_trade(signal, data) if signal != :hold
end

# Register update callback (optional)
stream.on_update do |data|
  puts "📊 Price update: $#{data[:price]}"
end

# Feed live data (from WebSocket, API, etc.)
stream.update(
  price: 150.25,
  volume: 1_000_000,
  timestamp: Time.now
)

# Access real-time indicators
rsi = stream.indicator(:rsi, period: 14)
sma = stream.indicator(:sma, period: 20)

# View stream statistics
stream.stats
#=> { ticker: 'AAPL', updates: 125, current_price: 150.25, ... }
```

### FPL Analysis (Future Period Loss/Profit)

Analyze potential future price movements with risk metrics:

```ruby
require 'sqa'

SQA.init
stock = SQA::Stock.new(ticker: 'AAPL')

# Calculate FPL for 14-day future period
fpl_data = stock.df.fpl(fpop: 14)
# Returns: [[min_delta, max_delta], ...] for each price point

# Full analysis with risk metrics
analysis = stock.df.fpl_analysis(fpop: 14)

analysis.first
#=> {
#  min_delta: -5.2,      # Worst loss percentage
#  max_delta: 8.7,       # Best gain percentage
#  risk: 13.9,           # Volatility (max - min)
#  direction: :UNCERTAIN,# :UP, :DOWN, :UNCERTAIN, :FLAT
#  magnitude: 1.75,      # Average expected movement
#  interpretation: "UNCERTAIN: 1.75% (±6.95% risk)"
#}

# Filter high-quality opportunities
good_indices = SQA::FPOP.filter_by_quality(
  analysis,
  min_magnitude: 5.0,     # Minimum average movement
  max_risk: 10.0,         # Maximum acceptable volatility
  directions: [:UP]       # Only bullish patterns
)

# Use with Strategy Generator for risk-aware pattern discovery
generator = SQA::StrategyGenerator.new(
  stock: stock,
  min_gain_percent: 10.0,
  fpop: 10,
  max_fpl_risk: 20.0,           # NEW: Filter high-volatility points
  required_fpl_directions: [:UP] # NEW: Only bullish patterns
)
```

**Key Benefits:**
- Captures both upside AND downside potential
- Measures volatility/risk during future period
- Classifies directional bias (UP/DOWN/UNCERTAIN/FLAT)
- Enables risk-adjusted opportunity filtering

### Market Regime Detection

Identify and adapt to changing market conditions:

```ruby
# Detect current market regime
regime = SQA::MarketRegime.detect(stock)
#=> {
#  type: :bull,           # :bull, :bear, :sideways
#  volatility: :low,      # :low, :medium, :high
#  strength: :strong,     # :weak, :moderate, :strong
#  lookback_days: 60,
#  detected_at: 2024-11-08
#}

# Analyze regime history
regimes = SQA::MarketRegime.detect_history(stock)
#=> [
#  { type: :bull, start_index: 0, end_index: 120, duration: 120 },
#  { type: :bear, start_index: 121, end_index: 200, duration: 79 },
#  ...
#]

# Split data by regime
regime_data = SQA::MarketRegime.split_by_regime(stock)
#=> {
#  bull: [{ prices: [...], start_index: 0, end_index: 120 }, ...],
#  bear: [...],
#  sideways: [...]
#}

# Use regime-specific strategies
current_regime = SQA::MarketRegime.detect(stock)
strategy = case current_regime[:type]
when :bull
  SQA::Strategy::VolumeBreakout
when :bear
  SQA::Strategy::MR
when :sideways
  SQA::Strategy::BollingerBands
end
```

**Key Benefits:**
- Different strategies for different market conditions
- Avoid using bull market strategies in bear markets
- Detect regime changes before they impact performance

### Seasonal Analysis

Discover calendar-dependent patterns:

```ruby
# Analyze seasonal performance
seasonal = SQA::SeasonalAnalyzer.analyze(stock)
#=> {
#  best_months: [10, 11, 12],        # October, November, December
#  worst_months: [5, 6, 7],          # May, June, July
#  best_quarters: [4, 1],            # Q4 and Q1
#  worst_quarters: [2, 3],
#  has_seasonal_pattern: true,
#  monthly_returns: { ... },
#  quarterly_returns: { ... }
#}

# Filter data for Q4 only (holiday shopping season)
q4_data = SQA::SeasonalAnalyzer.filter_by_quarters(stock, [4])
#=> { indices: [...], dates: [...], prices: [...] }

# Filter for specific months
dec_data = SQA::SeasonalAnalyzer.filter_by_months(stock, [12])

# Get context for specific date
context = SQA::SeasonalAnalyzer.context_for_date(Date.new(2024, 12, 15))
#=> {
#  month: 12,
#  quarter: 4,
#  month_name: "December",
#  quarter_name: "Q4",
#  is_year_end: true,
#  is_year_start: false,
#  is_holiday_season: true,
#  is_earnings_season: false
#}

# Discover patterns only for best months
generator = SQA::StrategyGenerator.new(stock: stock)
patterns = generator.discover_context_aware_patterns(
  analyze_seasonal: true
)

# valid_months stays empty unless a significant seasonal pattern was found
patterns.each do |pattern|
  puts pattern.context.valid_months  # [10, 11, 12] for Q4 patterns
end
```

**Real-World Examples:**
- Retail stocks: Q4 holiday shopping boost
- Tax prep stocks: Q1/Q4 seasonal surge
- Energy stocks: Summer driving season
- Agriculture stocks: Planting/harvest cycles

### Sector Analysis with KBS

Analyze patterns across related stocks using KBS blackboards:

```ruby
# Create sector analyzer (separate blackboard per sector, persisted in
# <data_dir>/sectors/<sector>.db)
analyzer = SQA::SectorAnalyzer.new

# Add stocks to technology sector
analyzer.add_stock('AAPL', sector: :technology)
analyzer.add_stock('MSFT', sector: :technology)
analyzer.add_stock('GOOGL', sector: :technology)

# Detect sector-wide regime
tech_stocks = [
  SQA::Stock.new(ticker: 'AAPL'),
  SQA::Stock.new(ticker: 'MSFT'),
  SQA::Stock.new(ticker: 'GOOGL')
]

sector_regime = analyzer.detect_sector_regime(:technology, tech_stocks)
#=> {
#  sector: :technology,
#  consensus_regime: :bull,  # Majority vote
#  sector_strength: 85.0,    # % of stocks bullish
#  stock_regimes: [...]
#}

# Discover patterns across entire sector
sector_patterns = analyzer.discover_sector_patterns(
  :technology,
  tech_stocks,
  min_gain_percent: 10.0,
  fpop: 10
)

# Patterns that work for MULTIPLE stocks in sector (tickers are lowercase)
sector_patterns.each do |sp|
  puts "Pattern found in: #{sp[:stocks].join(', ')}"
  puts "Avg gain: #{sp[:avg_gain].round(2)}%"
  puts "Conditions: #{sp[:conditions]}"
end

# Query sector blackboard
facts = analyzer.query_sector(:technology, :sector_pattern)

# Print sector summary
analyzer.print_sector_summary(:technology)
```

**Available Sectors:**
`:technology`, `:finance`, `:healthcare`, `:energy`, `:consumer`, `:industrial`, `:materials`, `:utilities`, `:real_estate`, `:communications`

**Key Benefits:**
- Leverage "stocks move together" in same sector
- Find patterns valid across multiple related stocks
- Persistent KBS blackboard tracks sector knowledge
- Cross-stock pattern validation

### Walk-Forward Validation

Prevent overfitting with time-series cross-validation:

```ruby
generator = SQA::StrategyGenerator.new(
  stock: stock,
  min_gain_percent: 10.0,
  fpop: 10
)

# Run walk-forward validation
results = generator.walk_forward_validate(
  train_size: 250,  # 1 year training window
  test_size: 60,    # 3 months testing window
  step_size: 30     # Step forward 1 month each iteration
)

# Only patterns that work out-of-sample
validated_patterns = results[:validated_patterns]

# Detailed results for each iteration
results[:validation_results].each do |r|
  puts "Train: #{r[:train_period]}"
  puts "Test:  #{r[:test_period]}"
  puts "Return: #{(r[:test_return] * 100).round(2)}%"
  puts "Sharpe: #{r[:test_sharpe]}"
end

# Statistics
all_returns = results[:validation_results].map { |r| r[:test_return] }
avg_return = all_returns.sum / all_returns.size
puts "Average out-of-sample return: #{(avg_return * 100).round(2)}%"
```

**How It Works:**
1. Split data into train/test windows
2. Discover patterns on training data
3. Test patterns on future (unseen) data
4. Roll forward and repeat
5. Only keep patterns that work out-of-sample

**Prevents:**
- Curve-fitting to historical noise
- Patterns that only worked in the past
- Overconfidence in backtest results

### Pattern Context System

Context-aware patterns that know when/where they're valid:

```ruby
# Discover patterns with full context
generator = SQA::StrategyGenerator.new(stock: stock, min_gain_percent: 10.0)

patterns = generator.discover_context_aware_patterns(
  analyze_regime: true,
  analyze_seasonal: true,
  sector: :technology
)

# Each pattern has rich context metadata
pattern = patterns.first
pattern.context.market_regime        #=> :bull
pattern.context.volatility_regime    #=> :low
pattern.context.valid_months         #=> [10, 11, 12]
pattern.context.valid_quarters       #=> [4, 1]
pattern.context.sector               #=> :technology
pattern.context.discovered_period    #=> "2020-01-01 to 2022-12-31"

# Runtime validation - check if pattern applies NOW
valid = pattern.context.valid_for?(
  date: Date.today,
  regime: :bull,
  sector: :technology
)

if valid
  # Execute strategy - context matches current conditions
  # (vector: an OpenStruct of current indicator values, e.g. rsi:)
  strategy = generator.generate_strategy(pattern_index: 0, strategy_type: :class)
  signal = strategy.trade(vector)
else
  # Skip - pattern not valid in current context
  puts "Pattern not valid for current conditions"
end

# Pattern summary includes context
puts pattern.to_s
#=> "Pattern(conditions=3, freq=12, gain=11.5%, success=75.0% [bull months:10,11,12 Q4,1 technology])"
```

**Context Metadata:**
- **Market regime**: Bull/bear/sideways classification
- **Seasonality**: Valid months/quarters
- **Sector**: Industry classification
- **Volatility regime**: Low/medium/high
- **Discovery period**: Date range the pattern was found in

**Key Benefits:**
- Patterns aren't universal - they're context-specific
- Avoid using patterns in wrong market conditions
- Seasonal awareness (Q4 retail patterns, etc.)
- Sector-specific strategies
- Runtime validation before execution

## Interactive Console

Launch an interactive Ruby console with SQA loaded:

```bash
sqa-console
```

This opens IRB with the SQA library pre-loaded, allowing you to experiment interactively:

```ruby
# Already loaded: require 'sqa'

SQA.init
stock = SQA::Stock.new(ticker: 'MSFT')
prices = stock.df["close_price"].to_a
sma = SQAI.sma(prices, period: 20)
```

## Examples

The `examples/` directory contains numbered demonstrations, from the basics to the advanced features:

- **`01_basic_usage.rb`** - Setup, indicators, portfolio, DataFrame, and a backtest
- **`02_strategy_generator.rb`** - Mine profitable patterns from history
- **`03_genetic_programming.rb`** - Evolve RSI parameters through natural selection
- **`04_kbs_strategy.rb`** - Build rule-based trading systems with RETE
- **`05_realtime_stream.rb`** - Process live price streams with callbacks
- **`06_fpop_analysis.rb`** - Future Period Loss/Profit analysis
- **`07_pattern_context.rb`** - Regime, seasonal, and sector context for patterns
- **`08_advanced_features.rb`** - Risk management, optimization, ensembles, multi-timeframe, pattern matching
- **`09_dividend_quality_screener.rb`** - Rank dividend stocks by quality, risk, and yield
- **`10_strategy_lab.rb`** - Validate a backtest with `SQA::Lab`

Run examples:
```bash
bundle exec ruby examples/03_genetic_programming.rb
bundle exec ruby examples/02_strategy_generator.rb
```

The examples read market data from `examples/sqa-example.db`, a small database shipped with the
repository, so they run offline from a fresh clone. See `examples/README.md` for detailed
documentation and integration patterns.

### Web Demo Application

For a complete web-based demonstration of SQA's capabilities, see the **[sqa_demo-sinatra](https://github.com/MadBomber/sqa_demo-sinatra)** gem. This Sinatra application provides a visual interface for exploring stock analysis, technical indicators, and trading strategies.

## Architecture

**Core Components:**

- **`SQA::DataFrame`** - Pure-Ruby columnar data container for time series
- **`SQA::Stock`** - Represents a stock with price history and metadata
- **`SQA::Ticker`** - Stock symbol validation and lookup
- **`SQA::Strategy`** - Trading strategy execution framework
- **`SQA::Config`** - Configuration management
- **`SQA::Store`** - SQLite persistence: `SQA::Store.market` (`sqa.db`) and `SQA::Store.portfolio` (`portfolio.db`)
- **`SQAI`** - Alias for `SQA::TAI` (technical indicators from sqa-tai gem)

**Advanced Components:**

- **`SQA::Portfolio`** - Position and trade tracking with P&L calculations
- **`SQA::Backtest`** - Strategy simulation with comprehensive metrics
- **`SQA::StrategyGenerator`** - Pattern mining from profitable historical trades
- **`SQA::GeneticProgram`** - Evolutionary algorithm for parameter optimization
- **`SQA::Strategy::KBS`** - RETE-based forward-chaining inference engine
- **`SQA::Stream`** - Real-time price stream processor with event callbacks
- **`SQA::FPOP`**, **`SQA::MarketRegime`**, **`SQA::SeasonalAnalyzer`**, **`SQA::SectorAnalyzer`** - Pattern context analysis
- **`SQA::RiskManager`**, **`SQA::PortfolioOptimizer`**, **`SQA::Ensemble`**, **`SQA::MultiTimeframe`**, **`SQA::PatternMatcher`** - Advanced analysis
- **`SQA::Lab`** - Strategy laboratory that validates a weight-based backtest

**Data Flow:**

1. Create `SQA::Stock` with ticker symbol
2. Stock reads its prices from `sqa.db`, fetching any missing or newer bars from Alpaca (default), FMP, Yahoo Finance, or Alpha Vantage and storing them
3. Prices loaded into a `SQA::DataFrame`
4. Apply technical indicators via `SQAI` / `SQA::TAI`
5. Execute trading strategies to generate signals
6. Analyze results with statistical functions

**Design Patterns:**

- Plugin architecture for indicators and strategies
- Data source abstraction (Alpaca, FMP, Yahoo Finance, Alpha Vantage)
- Delegation to `SQA::DataFrame::Table` for DataFrame operations
- Configuration hierarchy: bundled defaults < `~/.config/sqa/sqa.yml` < `./config/sqa.yml` < `SQA_*` environment variables < values set in code

## Data Sources

`SQA::Stock` defaults to **Alpaca**. When a ticker's first fetch fails it tries
**FMP**, then **Yahoo Finance**, then **Alpha Vantage**, and records whichever source
answered as that ticker's source. All adapters share the same
`self.recent(ticker, full:, from_date:)` interface.

Once a ticker is in `sqa.db`, SQA asks its source only for bars newer than the
last one stored, and only when a newer completed trading session exists, at
most once every `price_recheck_minutes` (default 30). `lazy_update: true` turns
these refreshes off.

### Alpaca — default

- **URL:** [https://alpaca.markets/](https://alpaca.markets/) (Market Data API)
- **API Key:** Required (free Basic plan) — `APCA_API_KEY_ID` and `APCA_API_SECRET_KEY`
- **Free tier:** full-market (SIP) daily bars back to 2016, as long as a
  request ends at least 15 minutes in the past; split-adjusted
- One request can cover many tickers: `SQA::DataFrame::Alpaca.recent_many`

```ruby
stock = SQA::Stock.new(ticker: 'NVDA')           # source: :alpaca is the default
```

### FMP (Financial Modeling Prep) — fallback

- **URL:** [https://site.financialmodelingprep.com/](https://site.financialmodelingprep.com/)
- **API Key:** Required (free tier available)
- **Environment Variable:** `FMP_API_KEY`
- **Free tier:** ~250 requests/day, up to ~5 years of daily history; many
  symbols refused (HTTP 402)

```ruby
stock = SQA::Stock.new(ticker: 'GOOGL', source: :fmp)
```

### Yahoo Finance — fallback

**No API key required** — calls Yahoo's undocumented `chart` JSON API.

- **URL:** [https://finance.yahoo.com/](https://finance.yahoo.com/)
- **Rate limiting:** Yahoo may IP-rate-limit the crumb endpoint; set
  `YF_COOKIE` / `YF_CRUMB` from a browser session to bypass the handshake.
  After a rate-limit response SQA stops calling Yahoo for 15 minutes.
- Unofficial API, so it can break if Yahoo changes their site

```ruby
stock = SQA::Stock.new(ticker: 'AAPL', source: :yahoo_finance)
```

### Alpha Vantage — fallback

- **URL:** [https://www.alphavantage.co/](https://www.alphavantage.co/)
- **API Key:** Required — `AV_API_KEY` or `ALPHAVANTAGE_API_KEY`
- **Free tier:** 25 calls/day; full history is now premium-only (free keys
  fall back to ~100 trading days)

```ruby
stock = SQA::Stock.new(ticker: 'GOOGL', source: :alpha_vantage)
```

### Stooq (not currently usable)

stooq.com now serves a JavaScript proof-of-work bot challenge on its CSV
endpoint, so `source: :stooq` cannot be reached by a plain HTTP client. The
adapter remains in the codebase in case that challenge is lifted.

### Legacy CSV files

Prices now live in `sqa.db`, not in per-ticker CSV files. If a ticker is not in
the database but a pre-SQLite `ticker.csv` (lowercase) exists in `SQA.data_dir`,
`SQA::Stock` imports it into `sqa.db` instead of fetching that history again (the
CSV file is left untouched). To migrate a whole legacy data directory at once:

```ruby
puts SQA::Store::Importer.new(data_dir: '~/sqa_data').run
```

## Contributing

Contributions are welcome! Got an idea for a new indicator or strategy? Want to improve the math or signals?

- **Bug reports and pull requests:** [https://github.com/MadBomber/sqa](https://github.com/MadBomber/sqa)
- **Technical indicators:** Contribute to [sqa-tai](https://github.com/MadBomber/sqa-tai)

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

---

**Remember:** This is an educational tool. Historical performance is not an indicator of future results. Never use this for real trading decisions.
