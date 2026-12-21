# Data Sources

SQA supports multiple data sources for historical stock price data.

## Available Data Sources

`SQA::Stock` defaults to **Alpaca**. When a fresh fetch from the requested
source fails (rate limit, missing key, network) it tries
`SQA::Stock::FALLBACK_SOURCES` in order -- **FMP**, then **Yahoo Finance**,
then **Alpha Vantage** -- and records whichever source answered as the ticker's source.
Every adapter exposes the same `self.recent(ticker, full:, from_date:)`
interface and returns data sorted oldest-first for TA-Lib.

```ruby
stock = SQA::Stock.new(ticker: 'AAPL')                          # Alpaca, with fallbacks
stock = SQA::Stock.new(ticker: 'AAPL', source: :yahoo_finance)  # ask Yahoo first
stock.source  # => the source the stored prices came from
```

Fetched bars are stored in the SQLite market store (`sqa.db` in the data
directory). Later loads read from the store and ask the source only for bars
newer than the last one stored -- and not at all when `lazy_update` is on,
when the source's API key is not set, when the stored data already covers the last completed session, or within
`price_recheck_minutes` (default 30) of the previous check.

### Alpaca (Primary)
Free Basic plan: full-market (SIP) daily bars back to 2016 for any listed
symbol, as long as a request ends at least 15 minutes in the past.

**Setup:** sign up at [app.alpaca.markets/signup](https://app.alpaca.markets/signup)
(a paper-trading account is enough), generate keys in the dashboard's
**API Keys** panel, then:
```bash
export APCA_API_KEY_ID="your_key_id"
export APCA_API_SECRET_KEY="your_secret_key"
```

**Features:**
- Daily historical OHLCV, split-adjusted; `adj_close_price` mirrors `close_price`
- `SQA::DataFrame::Alpaca.recent_many(tickers, from_date:)` fetches up to
  100 tickers per request
- HTTP 429 raises `RateLimitError`

### FMP — Financial Modeling Prep (Fallback)
Free API key, ~250 requests/day, up to ~5 years of daily history.

**Setup:**
```bash
export FMP_API_KEY="your_key_here"
```

**Features:**
- Daily historical OHLCV
- Much higher free-tier quota than Alpha Vantage (~250/day vs 25/day)
- No split/dividend-adjusted close — `adj_close_price` mirrors `close_price`
- API key required (free)

[Get API Key →](https://site.financialmodelingprep.com/)

### Yahoo Finance (Fallback)
The first fallback when the primary source fails; select it directly with
`source: :yahoo_finance`. Calls Yahoo's undocumented
`chart` JSON API (the same endpoints finance.yahoo.com uses).

**Features:**
- No API key required
- Provides a split/dividend-adjusted close
- After an HTTP 429 it stops calling Yahoo for 15 minutes (process-wide)
- Unofficial API — can break if Yahoo changes their site
- If Yahoo IP-rate-limits the crumb endpoint, set `YF_COOKIE` / `YF_CRUMB`
  (from a browser session) to bypass the handshake

### Alpha Vantage
The last-resort fallback; select it directly with `source: :alpha_vantage`.

**Setup:**
```bash
export AV_API_KEY="your_key_here"
```

**Features:**
- Only 25 requests/day on the free tier
- Full history (`full: true`) is now premium-only; free keys fall back to
  ~100 trading days

[Get API Key →](https://www.alphavantage.co/support/#api-key)

### Stooq (not currently usable)
stooq.com now serves a JavaScript proof-of-work bot challenge on its CSV
endpoint, so `source: :stooq` cannot be reached by a plain HTTP client. The
adapter remains in the codebase in case that challenge is lifted.

### CSV Files (Import)
Import your own data from CSV files. Column headers are lowercase and use
either SQA's names or the short forms (`date`, `open`, `high`, `low`,
`close`, `adjusted_close`, `volume`); a missing adjusted close falls back to
the close.

**Format:**
```csv
timestamp,open_price,high_price,low_price,close_price,adj_close_price,volume
2024-01-02,150.0,152.0,149.0,151.0,151.0,1000000
```

Place the file in the data directory (`~/sqa_data/`) named `{ticker}.csv`
(e.g. `aapl.csv`). The first time that ticker is loaded and the store holds no
prices for it, the CSV is imported into `sqa.db`; the file itself is left
untouched. To import a whole legacy data directory at once:

```ruby
puts SQA::Store::Importer.new(data_dir: '~/sqa_data').run
```

## Data Format

SQA uses a standardized column format:

- `timestamp` - Date of trading day
- `open_price` - Opening price
- `high_price` - Highest price
- `low_price` - Lowest price
- `close_price` - Closing price
- `adj_close_price` - Adjusted closing price
- `volume` - Trading volume

## Configuration

Set the data directory (where `sqa.db` and `portfolio.db` live) in config:

```ruby
SQA.config.data_dir = "/path/to/data"
```

Or via environment:

```bash
export SQA_DATA_DIR="/path/to/data"
```
