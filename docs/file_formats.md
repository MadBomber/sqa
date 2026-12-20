# File Formats

This document describes the file formats SQA uses for data import and export.

SQA's own persistence is two SQLite databases in the data directory
(`~/sqa_data` by default): `sqa.db` for market data (`SQA::Store.market`)
and `portfolio.db` for portfolios and trades (`SQA::Store.portfolio`). The CSV
formats below are for exchanging data with other tools and for importing
pre-SQLite data.

## Portfolio CSV Formats

The `SQA::Portfolio` class supports two CSV file formats for different purposes: positions (holdings) and trade history.

To keep a portfolio between runs, save it to `portfolio.db` instead:

```ruby
SQA::Store.portfolio.save_portfolio(portfolio, as: 'My Paper Portfolio')
portfolio = SQA::Store.portfolio.load_portfolio('My Paper Portfolio')
```

### Portfolio Positions CSV

This format is used to save and load current portfolio holdings.

**Methods:**
- `portfolio.save_to_csv(filename)` - Save positions
- `SQA::Portfolio.load_from_csv(filename)` - Load positions

**Schema:**

| Column | Type | Description |
|--------|------|-------------|
| `ticker` | String | Stock ticker symbol (e.g., 'AAPL', 'MSFT') |
| `shares` | Integer | Number of shares currently held |
| `avg_cost` | Float | Average cost per share (cost basis) |
| `total_cost` | Float | Total cost basis for the entire position |

**Example File (`portfolio.csv`):**

```csv
ticker,shares,avg_cost,total_cost
AAPL,100,150.0,15000.0
MSFT,50,300.0,15000.0
GOOG,25,120.0,3000.0
```

**Usage:**

```ruby
# Save current positions to CSV
portfolio = SQA::Portfolio.new(initial_cash: 100_000)
portfolio.buy('AAPL', shares: 100, price: 150.0)
portfolio.buy('MSFT', shares: 50, price: 300.0)
portfolio.save_to_csv('my_portfolio.csv')

# Load positions from CSV
loaded_portfolio = SQA::Portfolio.load_from_csv('my_portfolio.csv')
loaded_portfolio.position('AAPL').shares  # => 100
```

**Notes:**
- The CSV includes only current positions (open holdings)
- Cash balance is NOT saved in the CSV; a loaded portfolio starts with zero cash (set it with `portfolio.cash = ...`)
- Use this format for portfolio snapshots and position tracking

---

### Trade History CSV

This format is used to export the complete log of all buy and sell transactions.

**Methods:**
- `portfolio.save_trades_to_csv(filename)` - Export trade history

**Schema:**

| Column | Type | Description |
|--------|------|-------------|
| `date` | Date | Trade execution date (YYYY-MM-DD format) |
| `ticker` | String | Stock ticker symbol |
| `action` | Symbol | Trade type: `buy` or `sell` |
| `shares` | Integer | Number of shares traded |
| `price` | Float | Price per share at execution |
| `total` | Float | Total transaction value (shares × price) |
| `commission` | Float | Commission paid for the trade |

**Example File (`trades.csv`):**

```csv
date,ticker,action,shares,price,total,commission
2024-01-15,AAPL,buy,100,150.0,15000.0,1.0
2024-01-20,MSFT,buy,50,300.0,15000.0,1.0
2024-02-05,AAPL,sell,50,160.0,8000.0,1.0
2024-02-15,GOOG,buy,25,120.0,3000.0,1.0
2024-03-01,MSFT,sell,25,310.0,7750.0,1.0
```

**Usage:**

```ruby
# Execute some trades
portfolio = SQA::Portfolio.new(initial_cash: 100_000, commission: 1.0)
portfolio.buy('AAPL', shares: 100, price: 150.0, date: Date.parse('2024-01-15'))
portfolio.buy('MSFT', shares: 50, price: 300.0, date: Date.parse('2024-01-20'))
portfolio.sell('AAPL', shares: 50, price: 160.0, date: Date.parse('2024-02-05'))

# Export complete trade history
portfolio.save_trades_to_csv('trade_history.csv')
```

**Notes:**
- This format is write-only (no corresponding `load_trades_from_csv()` method)
- Use for audit trails, tax reporting, and performance analysis
- Each row represents a single executed trade
- The `total` column does NOT include commission (commission is tracked separately)

---

## Stock Data CSV Format

Stock price and volume data is stored in the `prices` table of `sqa.db`. The
same columns are used when a DataFrame is exported to CSV, and when a CSV is
imported:

**Schema:**

| Column | Type | Description |
|--------|------|-------------|
| `timestamp` | String | Date in YYYY-MM-DD format |
| `open_price` | Float | Opening price |
| `high_price` | Float | Highest price during the period |
| `low_price` | Float | Lowest price during the period |
| `close_price` | Float | Closing price |
| `adj_close_price` | Float | Adjusted closing price (accounts for splits/dividends) |
| `volume` | Integer | Trading volume |

**Example File (`aapl.csv`):**

```csv
timestamp,open_price,high_price,low_price,close_price,adj_close_price,volume
2023-01-03,130.28,130.90,124.17,125.07,124.38,112117500
2023-01-04,126.89,128.66,125.08,126.36,125.66,89113600
2023-01-05,127.13,127.77,124.76,125.02,124.33,80962700
```

**Importing a CSV:**
- Place it in the data directory (`~/sqa_data/` by default) named `{ticker}.csv` (e.g., `aapl.csv`)
- The first time that ticker is loaded and `sqa.db` holds no prices for it, the file is imported into the store; the file is left untouched
- Lowercase headers only: SQA's names above, or the short forms `date`, `open`, `high`, `low`, `close`, `adjusted_close`; a missing adjusted close falls back to the close
- `SQA::Store::Importer.new(data_dir: '~/sqa_data').run` imports a whole legacy directory at once

**Data Ordering:**
- **CRITICAL:** Data MUST be in ascending chronological order (oldest first, newest last)
- This ordering is required for TA-Lib compatibility
- Index [0] = oldest data point, Index [last] = newest data point

**Usage:**

```ruby
# Stock data is automatically loaded from / saved to sqa.db
stock = SQA::Stock.new(ticker: 'AAPL')
stock.df.to_csv('aapl_export.csv')  # Export to a CSV file

# Load a DataFrame from a CSV file (does not touch the store)
df = SQA::DataFrame.load(source: 'aapl_export.csv')
```

**Notes:**
- Data is automatically fetched from Alpaca (default), with FMP, Yahoo Finance and then Alpha Vantage as fallbacks, on first load
- Later updates fetch only newer bars; the `(ticker, timestamp)` primary key absorbs any overlap
- FMP has no adjusted close, so for FMP-sourced data `adj_close_price` equals `close_price`
- Use `adj_close_price` for calculations that need to account for corporate actions

---

## Stock Metadata Format

Stock metadata (company information) is stored in the `stocks` table of
`sqa.db`: `ticker`, `name`, `exchange` and `source` as columns, with
`overview` and `indicators` as JSON documents. `SQA::DataFrame::Data#to_json`
produces the same shape, and a legacy `{ticker}.json` file in this shape is
picked up by `SQA::Store::Importer`.

**Example (`stock.data.to_json`):**

```json
{
  "ticker": "aapl",
  "name": "Apple Inc.",
  "exchange": "NASDAQ",
  "source": "fmp",
  "indicators": {},
  "overview": {
    "symbol": "AAPL",
    "asset_type": "Common Stock",
    "name": "Apple Inc.",
    "exchange": "NASDAQ",
    "currency": "USD",
    "country": "USA",
    "sector": "TECHNOLOGY",
    "industry": "ELECTRONIC COMPUTERS",
    "market_capitalization": 2500000000000,
    "pe_ratio": 28.5,
    "eps": 6.05,
    "dividend_per_share": 0.92,
    "dividend_yield": 0.0055
  }
}
```

**Usage:**

The overview comes from Alpha Vantage's `OVERVIEW` call (when `AV_API_KEY`
is set) and can be enriched from FMP with `stock.merge_fmp_overview`.

```ruby
stock = SQA::Stock.new(ticker: 'AAPL')
stock.data.overview['market_capitalization']  # => 2500000000000
stock.data.overview['pe_ratio']  # => 28.5
```

---

## Configuration File Format

Configuration is managed by `myway_config`. The auto-discovered user config
is **`~/.config/sqa/sqa.yml`** (XDG); a project config at `./config/sqa.yml`
overrides it. Bundled defaults live in `lib/sqa/config/defaults.yml`.

**Example YAML (`~/.config/sqa/sqa.yml`):**

```yaml
data_dir: ~/sqa_data
lazy_update: false
log_level: info
plotting_library: gruff
```

You can also load an **explicit** config file of any supported type
(YAML/TOML/JSON) at an arbitrary path via `config.config_file = "..."`
followed by `config.from_file`, and write the current config back out with
`config.dump_file`.

**Example TOML:**

```toml
data_dir = "~/sqa_data"
lazy_update = false
log_level = "info"
plotting_library = "gruff"
```

**Available Configuration Options:**

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `data_dir` | String | `~/sqa_data` | Directory holding the SQLite databases |
| `database_filename` | String | `sqa.db` | Market database, relative to `data_dir` |
| `portfolio_database_filename` | String | `portfolio.db` | Portfolio database, relative to `data_dir` |
| `lazy_update` | Boolean | `false` | If true, never ask a source for new bars when data is stored |
| `price_recheck_minutes` | Integer | `30` | Minutes before asking a source again about a ticker (0 disables) |
| `portfolio_filename` | String | `portfolio.csv` | Positions CSV name for import/export |
| `trades_filename` | String | `trades.csv` | Trades CSV name for import/export |
| `log_level` | Symbol | `:info` | Logging level (`:debug`, `:info`, `:warn`, `:error`, `:fatal`) |
| `debug` | Boolean | `false` | Enable debug mode |
| `verbose` | Boolean | `false` | Enable verbose output |
| `plotting_library` | Symbol | `:gruff` | Plotting library to use |

Each option can also be set with an `SQA_`-prefixed environment variable
(e.g. `SQA_DATA_DIR`, `SQA_LAZY_UPDATE`).

**Usage:**

```ruby
# Adjust configuration at runtime, after SQA.init
SQA.init
SQA.config.data_dir    = '/path/to/data'
SQA.config.lazy_update = true
```

---

## See Also

- [API Reference - Portfolio](api-reference/sqa_portfolio.md)
- [API Reference - Stock](api-reference/sqa_stock.md)
- [API Reference - DataFrame](api-reference/sqa_dataframe.md)
- [Data Frame Documentation](data_frame.md)
