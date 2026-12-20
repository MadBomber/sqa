# Core Concepts

Understanding the fundamental building blocks of SQA.

## Overview

SQA is built around several key concepts that work together to provide a comprehensive stock analysis framework. This page explains the architecture and how all the pieces fit together.

## System Architecture

![System Architecture](../assets/images/system-architecture.svg)

## Key Components

### 1. Stock Object (`SQA::Stock`)

The primary domain object representing a stock with all its associated data.

**Responsibilities:**
- Load historical price data from the market store, fetching only what is missing
- Fetch company overview information
- Persist metadata and daily bars in the SQLite market store (`sqa.db`)
- Provide access to DataFrame for analysis

**Example:**
```ruby
stock = SQA::Stock.new(ticker: 'AAPL')

# Access data
stock.ticker      # => "aapl"
stock.name        # => "Apple Inc"
stock.exchange    # => "NASDAQ"
stock.df          # => SQA::DataFrame with price/volume
stock.overview    # => Hash with company details
```

### 2. DataFrame (`SQA::DataFrame`)

Column-oriented container for time series data, backed by the pure-Ruby
`SQA::DataFrame::Table`.

**Key Features:**
- Pure Ruby, no native extension
- Immutable tables: `sort`, `filter`, `unique`, `vstack`, `rename` return a new table
- CSV/JSON import, CSV export
- Unknown methods are delegated to the underlying `Table` (`df.data`)

**Standard Columns:**
| Column | Description |
|--------|-------------|
| `timestamp` | Date of trading day |
| `open_price` | Opening price |
| `high_price` | Highest price |
| `low_price` | Lowest price |
| `close_price` | Closing price |
| `adj_close_price` | Split/dividend adjusted price |
| `volume` | Trading volume |

**Example:**
```ruby
df = stock.df

# Column operations
prices = df["adj_close_price"].to_a
volumes = df["volume"].to_a

# Statistics (each column is an Enumerable SQA::DataFrame::Series)
df.data["close_price"].mean
df.data["volume"].sum
```

### 3. Technical Indicators (`SQAI` / `SQA::TAI`)

150+ technical indicators provided by the `sqa-tai` gem, which wraps TA-Lib.

**Categories:**
- **Overlap Studies**: SMA, EMA, Bollinger Bands
- **Momentum**: RSI, MACD, Stochastic
- **Volume**: OBV, AD, ADOSC
- **Volatility**: ATR, NATR, True Range
- **Cycle**: Hilbert Transform indicators
- **Pattern**: Candlestick pattern recognition

**Example:**
```ruby
prices = stock.df["adj_close_price"].to_a

# Single-value indicators
sma = SQAI.sma(prices, period: 20)
rsi = SQAI.rsi(prices, period: 14)

# Multi-value indicators
macd, signal, histogram = SQAI.macd(prices)
upper, middle, lower = SQAI.bbands(prices, period: 20)
```

### 4. Trading Strategies (`SQA::Strategy`)

Framework for creating and executing trading rules.

**Interface:**
```ruby
# All strategies implement this interface
class SQA::Strategy::MyStrategy
  def self.trade(vector)
    # Returns :buy, :sell, or :hold
  end
end
```

**Built-in Strategies:**
- RSI, MACD, SMA, EMA
- Bollinger Bands, Stochastic
- Volume Breakout, Mean Reversion
- KBS (Knowledge-Based System)
- Consensus (aggregates multiple strategies)

**Example:**
```ruby
require 'ostruct'

vector = OpenStruct.new(
  rsi: { trend: :over_sold, value: 28 },
  prices: prices
)

signal = SQA::Strategy::RSI.trade(vector)
# => :buy
```

### 5. Portfolio (`SQA::Portfolio`)

Track positions, calculate P&L, and manage trades.

**Features:**
- Position tracking (shares per ticker)
- Commission handling
- Realized/unrealized P&L
- Trade history

**Example:**
```ruby
portfolio = SQA::Portfolio.new(initial_cash: 10_000, commission: 1.0)
portfolio.buy('AAPL', shares: 10, price: 150.0)
portfolio.sell('AAPL', shares: 5, price: 160.0)

portfolio.cash        # Remaining cash
portfolio.positions   # Current holdings
portfolio.trades      # Trade history
```

### 6. Backtesting (`SQA::Backtest`)

Simulate strategies on historical data.

**Metrics Generated:**
- Total return, annualized return
- Sharpe ratio
- Maximum drawdown
- Win rate, profit factor
- Number of trades

**Example:**
```ruby
backtest = SQA::Backtest.new(
  stock: stock,
  strategy: SQA::Strategy::RSI,
  initial_capital: 10_000
)

results = backtest.run
puts "Return: #{(results.total_return * 100).round(2)}%"
puts "Sharpe: #{results.sharpe_ratio}"
```

## Data Flow

Understanding how data flows through SQA:

![Data Flow](../assets/images/data-flow.svg)

## Data Ordering Convention

**Critical**: TA-Lib requires data in **ascending chronological order** (oldest first).

```ruby
# Correct order
prices = [100, 102, 105, 103, 108]  # oldest → newest
#          ^                    ^
#        index 0            index -1

# Access latest value
current_price = prices.last  # or prices[-1]

# Calculate indicator
rsi = SQAI.rsi(prices, period: 14)
current_rsi = rsi.last  # Most recent RSI value
```

## Configuration

SQA uses a hierarchical configuration system (built on `myway_config`):

```
1. Bundled defaults (lib/sqa/config/defaults.yml, lowest priority)
2. XDG user config (~/.config/sqa/sqa.yml)
3. Project config (./config/sqa.yml)
4. Environment variables (SQA_* prefix)
5. Programmatic / runtime settings (highest priority)
```

**Key Settings:**
```yaml
# ~/.config/sqa/sqa.yml
data_dir: ~/sqa_data
log_level: info
debug: false
verbose: false
lazy_update: false
```

**Environment Variables:**
```bash
export APCA_API_KEY_ID="your_key_id"       # Alpaca, the default price source
export APCA_API_SECRET_KEY="your_secret"
export FMP_API_KEY="your_fmp_key"          # optional fallback
export AV_API_KEY="your_alpha_vantage_key" # optional
export SQA_DATA_DIR="~/my_data"
export SQA_DEBUG=true
```

## File Storage

SQA stores data in two SQLite databases in the configured data directory
(default: `~/sqa_data`):

```
~/sqa_data/
├── sqa.db           # SQA::Store.market: stocks (metadata), prices (daily bars),
│                    #   tickers (symbol universe), price_checks
└── portfolio.db     # SQA::Store.portfolio: portfolios, trades, positions, valuations
```

`sqa.db` holds only re-fetchable market data and can be deleted safely;
`portfolio.db` is kept separate because it cannot be re-fetched. The file
names come from the `database_filename` and `portfolio_database_filename`
settings. A pre-SQLite `<ticker>.csv` found in the data directory is imported
automatically the first time that ticker is loaded.

```ruby
SQA::Store.market.prices('aapl').last
# => {"timestamp" => "2026-12-11", "open_price" => 341.42, ..., "volume" => 41328814}
```

## Module Structure

```
SQA
├── Stock                 # Primary domain object
├── Store                 # SQLite persistence
│   ├── Market            # sqa.db
│   └── Portfolio         # portfolio.db
├── DataFrame             # Time series data wrapper
│   ├── Table             # Pure-Ruby columnar table
│   ├── Data              # Stock metadata class
│   ├── Alpaca            # Alpaca adapter (default)
│   ├── Fmp               # FMP adapter (fallback)
│   ├── YahooFinance      # Yahoo Finance adapter (fallback)
│   ├── AlphaVantage      # Alpha Vantage adapter (fallback)
│   └── Stooq             # Stooq adapter (currently unreachable)
├── Strategy              # Strategy framework
│   ├── RSI               # RSI strategy
│   ├── MACD              # MACD strategy
│   ├── BollingerBands    # Bollinger Bands strategy
│   ├── KBS               # Knowledge-based system
│   └── ...               # Other strategies
├── Portfolio             # Position tracking
├── Backtest              # Historical simulation
├── Config                # Configuration management
├── Ticker                # Symbol validation
└── FPOP                  # Future Period analysis
```

## Learn More

<div class="grid cards" markdown>

-   :material-table:{ .lg .middle } __DataFrames__

    ---

    Pure-Ruby columnar time series tables

    [:octicons-arrow-right-24: DataFrame Guide](../data_frame.md)

-   :material-chart-bell-curve:{ .lg .middle } __Indicators__

    ---

    150+ technical analysis indicators via sqa-tai gem

    [:octicons-arrow-right-24: Indicators](../indicators/index.md)

-   :material-strategy:{ .lg .middle } __Strategies__

    ---

    Framework for creating and executing trading strategies

    [:octicons-arrow-right-24: Strategies](../strategy.md)

-   :material-briefcase:{ .lg .middle } __Portfolio__

    ---

    Track positions, P&L, and trade history

    [:octicons-arrow-right-24: Portfolio](../advanced/portfolio.md)

-   :material-chart-timeline:{ .lg .middle } __Backtesting__

    ---

    Test strategies on historical data

    [:octicons-arrow-right-24: Backtesting](../advanced/backtesting.md)

-   :material-cog:{ .lg .middle } __Configuration__

    ---

    Set up data directories and API keys

    [:octicons-arrow-right-24: Installation](../getting-started/installation.md)

</div>

## Design Principles

### 1. Plugin Architecture
Strategies are pluggable modules that follow a common interface. Add new strategies without modifying core code.

### 2. Data Source Abstraction
Multiple data providers (FMP, Yahoo Finance, Alpha Vantage) share a common `recent(ticker, full:, from_date:)` interface. Easy to add new sources.

### 3. Column-Oriented Data
Pull a column out once with `df["col"].to_a` and work on the Array rather than looping over rows.

### 4. Educational Focus
Clear documentation, transparent algorithms, and honest risk disclaimers.

### 5. Separation of Concerns
- Data fetching is separate from analysis
- Indicators are separate from strategies
- Strategies are separate from execution
