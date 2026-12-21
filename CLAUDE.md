# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SQA (Stock Qualitative Analysis) is a Ruby library for stock market technical analysis designed for educational purposes. It provides high-performance data structures, trading strategies, and integrates with the `sqa-tai` gem for 150+ technical indicators.

**Important:** SQA is a **library-only gem** with no CLI functionality. The `sqa-console` executable launches an IRB console for interactive experimentation.

## Common Development Commands

### Running Tests
```bash
asgard test        # Run unit tests (minitest 6, no rake), with SimpleCov coverage in coverage/
```

### Building and Installing
```bash
asgard install     # Install gem locally
asgard build       # Build gem package (runs the quality gate first)
```

### Code Quality
```bash
asgard quality     # All quality gates; must show no FAIL
```

### Documentation
```bash
asgard toc         # Update README table of contents (tocer)
asgard docs build  # YARD API markdown + MkDocs site (also: serve, clean, deploy)
```

### Interactive Console
```bash
sqa-console        # Launch IRB with SQA library loaded
```

## Architecture Overview

### Core Module Structure
- **SQA::Stock**: Primary domain object representing a stock with price history and metadata
- **SQA::DataFrame**: Column-oriented container for time series data, backed by the pure-Ruby `SQA::DataFrame::Table`
- **SQA::DataFrame::Data**: Stock metadata storage (ticker, name, exchange, source, indicators, overview)
- **SQAI / SQA::TAI**: Access to 150+ technical indicators from `sqa-tai` gem (TA-Lib wrapper)
- **SQA::Strategy**: Trading strategy framework with 12+ built-in strategies
- **SQA::Portfolio**: Position and trade tracking with P&L calculations (265 lines)
- **SQA::Backtest**: Strategy simulation with comprehensive performance metrics (345 lines)
- **SQA::Ticker**: Stock symbol validation and lookup
- **SQA::Config**: Configuration management with YAML/TOML support

### Advanced Module Structure
- **SQA::StrategyGenerator**: Reverse-engineer profitable trades to discover patterns (690 lines, enhanced with Pattern Context)
- **SQA::GeneticProgram**: Evolutionary algorithm for strategy parameter optimization (259 lines)
- **SQA::Strategy::KBS**: RETE-based forward-chaining inference engine (454 lines)
- **SQA::Stream**: Real-time price stream processor with callbacks (343 lines)
- **SQA::FPOP**: Future Period Loss/Profit analysis utilities (243 lines)
- **SQA::MarketRegime**: Bull/bear/sideways market detection with volatility analysis (176 lines)
- **SQA::SeasonalAnalyzer**: Calendar-dependent pattern discovery (monthly/quarterly) (185 lines)
- **SQA::SectorAnalyzer**: Cross-stock analysis with KBS blackboards per sector (242 lines)
- **SQA::RiskManager**: Comprehensive risk management with VaR, CVaR, position sizing (566 lines)
- **SQA::PortfolioOptimizer**: Multi-objective portfolio optimization and rebalancing (389 lines)
- **SQA::Ensemble**: Strategy combination with voting and meta-learning (358 lines)
- **SQA::MultiTimeframe**: Multi-timeframe analysis and trend alignment (398 lines)
- **SQA::PatternMatcher**: Pattern similarity search with forecasting (567 lines)
- **SQA::Lab**: Strategy research workflow that validates a backtest (`lib/sqa/lab/`, tests in `test/lab/`). Entry point `SQA::Lab.evaluate(bars, signal:, current:, rows:, cols:)` returns an `Evaluation` with `verdict` / `checks` / `to_markdown`. Signals are causal, UNSHIFTED target weights per bar (the engine applies the next-open lag — never lag a signal yourself); the per-side fee never defaults to 0. Separate from the share-based `SQA::Backtest`, which fills on the signal bar's close. See `docs/advanced/strategy-lab.md`.

- **SQA::Screener**: Stock screener (`lib/sqa/screener.rb` + `lib/sqa/screener/`, tests in `test/screener_test.rb`). `SQA::Screener.run(where, order:, limit:, columns:, tickers:, as_of:, bars:, stale:, store:)` returns one Hash per ticker whose latest bar meets an SQLite condition. Bare names in the condition are prices or TA-Lib indicators parsed by `Column` (`<function>[_<option>...][_<output>][_<series>][_prev[N]]`); `Call` builds each TA-Lib run from `SQA::TAI::Native.function_info` (no per-indicator code), `Bars` memoizes calls per ticker, `Expression` finds names (a name followed by `(` is an SQL function), `Universe` picks tickers/bars, `Library` reads named screens from `screens.yml` in the XDG config dir (`SQA::Screener.named(name, **overrides)`; `Screener#save(name, description:, replace:)` writes one through `ScreensFile`, which appends or swaps only that screen's lines as text so the hand-edited file keeps its comments; the user keeps 50 in `~/.config/sqa/screens.yml`). Rows are evaluated in an in-memory SQLite DB; `sqa.db` is only read. `Call.param_key` mirrors sqa-tai's private `normalize_parameter_name`, and sqa-tai silently ignores unknown option keywords, so `test_options_reach_ta_lib` guards that the two stay in step. See `docs/advanced/screener.md`.

### Data Flow

**Basic Flow:**
1. Create `SQA::Stock` with ticker symbol
2. Stock fetches data from Alpaca (default), falling back to FMP, Yahoo Finance, then Alpha Vantage
3. Data stored in `SQA::DataFrame`
4. Apply technical indicators via `SQAI` / `SQA::TAI` (from sqa-tai gem)
5. Execute trading strategies to generate buy/sell/hold signals
6. Analyze results with statistical functions

**Advanced Workflows:**

**Backtesting:**
1. Load historical data via `SQA::Stock`
2. Create `SQA::Backtest` with stock, strategy, and capital
3. Backtest simulates trades using `SQA::Portfolio`
4. Returns `Results` with metrics: Sharpe ratio, max drawdown, win rate, etc.

**Pattern Discovery:**
1. `SQA::StrategyGenerator` scans historical data for profitable points
2. Identifies indicator states at each profitable entry
3. Mines patterns from indicator combinations
4. Generates executable strategies from patterns
5. Strategies can be backtested or used live

**Parameter Optimization:**
1. `SQA::GeneticProgram` defines parameter space (genes)
2. Creates random population of strategies
3. Evaluates fitness via backtesting
4. Evolves through selection, crossover, mutation
5. Returns best individual with optimal parameters

**Real-Time Trading:**
1. `SQA::Stream` receives live price updates
2. Maintains rolling window of recent data
3. Calculates indicators on-the-fly (with caching)
4. Executes multiple strategies in parallel
5. Aggregates signals and fires callbacks
6. Callbacks can execute trades, send alerts, log data

**FPL Analysis:**
1. `SQA::FPOP.fpl(prices, fpop: 10)` calculates min/max future deltas
2. `SQA::FPOP.fpl_analysis(prices, fpop: 10)` adds risk metrics and direction
3. `SQA::FPOP.filter_by_quality()` filters by magnitude, risk, direction
4. Integration with `StrategyGenerator` via `max_fpl_risk` parameter
5. DataFrame convenience methods: `df.fpl()` and `df.fpl_analysis()`

**Market Regime Analysis:**
1. `SQA::MarketRegime.detect(stock)` classifies current market
2. Returns regime type (bull/bear/sideways), volatility, and strength
3. `detect_history(stock)` identifies regime changes over time
4. `split_by_regime(stock)` groups data by regime periods
5. Enables regime-specific strategy selection

**Seasonal Pattern Discovery:**
1. `SQA::SeasonalAnalyzer.analyze(stock)` finds calendar patterns
2. Identifies best/worst months and quarters
3. `detect_seasonality()` determines if patterns are significant
4. `filter_by_months()` and `filter_by_quarters()` extract seasonal data
5. Enables time-of-year pattern validation

**Sector Analysis:**
1. `SQA::SectorAnalyzer` creates KBS blackboard per sector
2. Stocks registered with sector classification
3. `discover_sector_patterns()` finds cross-stock patterns
4. `detect_sector_regime()` gets consensus market view
5. Persistent SQLite storage for each sector's knowledge base

**Context-Aware Pattern Discovery:**
1. `StrategyGenerator.discover_context_aware_patterns()` adds metadata
2. Patterns tagged with market regime, valid months/quarters, sector
3. `PatternContext.valid_for?(date, regime, sector)` runtime validation
4. `walk_forward_validate()` prevents overfitting with out-of-sample testing
5. Patterns know when they should and shouldn't be used

**Risk Management:**
1. `SQA::RiskManager.var(returns, confidence: 0.95)` calculates Value at Risk
2. `SQA::RiskManager.cvar(returns)` for Conditional VaR (Expected Shortfall)
3. Position sizing: `kelly_criterion()`, `fixed_fractional()`, `percent_volatility()`
4. Risk metrics: `sharpe_ratio()`, `sortino_ratio()`, `calmar_ratio()`
5. `max_drawdown()` and `monte_carlo_simulation()` for risk assessment

**Portfolio Optimization:**
1. `SQA::PortfolioOptimizer.maximum_sharpe(returns_matrix)` finds optimal weights
2. `minimum_variance()` and `risk_parity()` for conservative allocations
3. `efficient_frontier()` generates risk/return curve
4. `multi_objective()` optimizes multiple goals simultaneously
5. `rebalance()` calculates trades needed to reach target allocation

**Ensemble Strategies:**
1. `SQA::Ensemble.new(strategies: [...], voting_method: :majority)` combines strategies
2. Voting methods: `:majority`, `:weighted`, `:unanimous`, `:confidence`
3. `update_weight()` adjusts based on performance
4. `rotate()` selects best strategy for current market conditions
5. `backtest_comparison()` evaluates ensemble vs individuals

**Multi-Timeframe Analysis:**
1. `SQA::MultiTimeframe.new(stock: stock)` converts daily → weekly → monthly
2. `trend_alignment()` checks if all timeframes agree
3. `signal()` combines higher timeframe trend with lower timeframe timing
4. `support_resistance()` finds levels that appear across multiple timeframes
5. `detect_divergence()` identifies price/indicator disagreement

**Pattern Similarity Search:**
1. `SQA::PatternMatcher.find_similar(lookback: 10)` finds historical matches
2. Methods: `:euclidean`, `:dtw` (Dynamic Time Warping), `:correlation`
3. `forecast()` predicts future moves based on similar past patterns
4. `detect_chart_pattern()` finds double tops/bottoms, head & shoulders, triangles
5. `cluster_patterns()` groups similar patterns with k-means

### Key Design Patterns
- **Plugin Architecture**: Strategies are pluggable modules
- **Data Source Abstraction**: Multiple data providers (Alpaca, FMP, Yahoo Finance, Alpha Vantage) sharing a common `recent(ticker, full:, from_date:)` interface
- **Delegation Pattern**: DataFrame delegates unknown methods to its underlying `Table`
- **Configuration Hierarchy** (via `myway_config`): bundled defaults < XDG user config < project config < environment variables < programmatic overrides

## Important Implementation Notes

### Data Sources
`SQA::Stock`'s default source is `:alpaca` (a literal in `#initialize`; there
is no DEFAULT_SOURCE constant because Stock is at Reek's constant limit); when
the primary fresh fetch fails it tries `SQA::Stock::FALLBACK_SOURCES` in order
(`:fmp`, `:yahoo_finance`, then `:alpha_vantage`) and records whichever answered as the ticker's source. The
`stocks` row is written only once prices are stored, and a row without prices
is treated as a new ticker. All adapters live in `lib/sqa/data_frame/` and expose
`self.recent(ticker, full:, from_date:)`; plain daily-OHLCV sources with no
adjusted close (`Alpaca`, `Fmp`, `Stooq`) `extend SQA::DataFrame::DailyPriceSource` for
a shared `.recent` template (they only supply `COMPACT_DAYS` + a private
`.fetch_dataframe`).
- **Alpaca** — default (`source: :alpaca`). Without its keys a new ticker goes
  straight to the fallbacks. Free Basic plan
  (`APCA_API_KEY_ID` + `APCA_API_SECRET_KEY`): SIP daily bars back to 2016,
  each request ends 16 minutes ago (the free plan refuses the last 15),
  split-adjusted. `Alpaca.recent_many` batches 100 tickers per request;
  class shares go out as `BRK.B`, come back keyed `BRK-B`. 429 →
  `RateLimitError`.
- **FMP (Financial Modeling Prep)** — first fallback. `FMP_API_KEY` env var, ~250
  req/day, ~5yr history, but the free plan refuses many symbols (HTTP 402). Note the class is `SQA::DataFrame::Fmp` (camelized
  from `:fmp`), distinct from the fundamentals client `SQA::FMP` in
  `lib/sqa/fmp.rb`.
- **Yahoo Finance** — fallback, no key. Calls Yahoo's undocumented `chart`
  JSON API (cookie/crumb handshake; honors `YF_COOKIE`/`YF_CRUMB`). The old
  HTML-table scraper is gone. After a 429 (chart or crumb) it refuses all
  Yahoo calls for `RATE_LIMIT_COOLDOWN` (15 min, process-wide), raising
  `RateLimitError < ApiError`; the test helper clears `rate_limited_until`
  before each test.
- **Alpha Vantage** — still supported (`AV_API_KEY`/`ALPHAVANTAGE_API_KEY`)
  but only 25 req/day; `full: true` is premium-only, so free keys fall back
  to compact (~100 trading days).
- **Stooq** — adapter exists but stooq.com now serves a JS proof-of-work bot
  challenge, so it's unreachable from a plain HTTP client (not selectable).
- CSV file imports supported for historical data (place in data directory as `ticker.csv`)
- **Finviz** (`SQA::Finviz`, `lib/sqa/finviz.rb` + `finviz/parser.rb`, `finviz/quote.rb`) — not a
  price source: a scraper of Finviz's public quote page (`/stock?t=TICKER&p=d`; `/quote` answers 301
  to it), parsed with nokogiri into a `Finviz::Quote` (snapshot figures as shown, keyed by
  snake-cased label; categories; peers; analyst ratings; insider trades; news). It fills what the free
  APIs lack: short interest, ownership, analyst consensus and target, earnings date, peers. Finviz has
  no free API (exports are its paid Elite plan) and no terms page could be found (2026-12-20);
  robots.txt allows quote pages. A short User-Agent gets HTTP 403, hence the browser UA in `HEADERS`.
  Cached an hour per ticker in memory, paced 1 s apart, 15 min cooldown after 403/429. Selectors all
  live in `Parser::SELECTORS`: when Finviz redesigns, fix them there. Finviz nests layout tables, so
  the ratings table is the innermost one with a "Rating Change" header; "EPS next Y" appears twice
  (second becomes `:eps_next_y_growth`). Tests use `test/fixtures/finviz_quote.html`, a made-up
  company in Finviz's structure; `RUN_INTEGRATION_TESTS=1` reads a live page.
- **WallStreetZen** (`SQA::WallStreetZen`, `lib/sqa/wall_street_zen.rb` + `wall_street_zen/{parser,catalog,page}.rb`)
  — not a price source. The site is Rails + react_on_rails, so every page embeds its whole data as JSON in
  `<script class="js-react-on-rails-component">` (`Parser::PROPS_SCRIPT`, the one layout dependency); no
  nokogiri. Company URLs need the exchange (`/stocks/us/nasdaq/nvda`; `/stocks/<ticker>` 302s there), so
  `.company` resolves tickers through `/api/companies/search?q=` (exact ticker match; handles `BRK.B`) and
  remembers them. `Catalog::PAGES`/`SECTIONS` name the pages and their parts. Signed out, all of it is
  served except the analyst names on the newest ~5 ratings per stock (`locked: true`) and full financial
  statements (404). `/analysts?page=N` (100 a page, ~5,600 analysts) and `/analysts/<slug>` give analyst
  track records (win rate, average return, Sharpe, best/worst calls). robots.txt allows these paths; terms
  not reviewed (2026-12-20). Ratios are mostly fractions but not uniformly (market dividend yield 1.09 is a
  percentage). Tests use `test/fixtures/wall_street_zen_page.html`, made-up props; `RUN_INTEGRATION_TESTS=1`
  reads live pages.
- **`SQA::Polite`** (`lib/sqa/polite.rb`) — the pacing (`MIN_INTERVAL`), 403/429 cooldown
  (`RATE_LIMIT_COOLDOWN`) and `body!` status handling both scrapers `extend`; a new scraper should too
  (Exhale flags a copied `pace`/`read`).

**When `SQA::Stock` asks for new bars** (`should_update?`): not under
`lazy_update`, not without the source's API key, not when the newest stored bar
is at least `SQA::MarketCalendar.last_completed_session` (weekdays, 4:30 pm New
York, DST aware, no holiday list), and not within `price_recheck_minutes`
(default 30) of the ticker's last answered request, recorded in the
`price_checks` table (market store schema v2) so every program sharing
`sqa.db` respects it.

### Configuration
Built on the `myway_config` gem (`SQA::Config < MywayConfig::Base`).
- Schema + defaults: `lib/sqa/config/defaults.yml` (single source of truth)
- XDG user config: `~/.config/sqa/sqa.yml`; project config: `./config/sqa.yml`
- Explicit config file (any of YAML/TOML/JSON) still loadable via
  `config_file=` + `#from_file`; `#dump_file` writes it back out
- Data directory: `~/sqa_data/` (default, configurable)
- Environment variables (`SQA_*` prefix, e.g. `SQA_DATA_DIR`; `SQA_SCREENS_FILE`
  is the `screens_file` setting, the named screens file `SQA::Screener.named`
  reads, nil meaning `screens.yml` in the XDG config dir), plus:
  - `APCA_API_KEY_ID` and `APCA_API_SECRET_KEY` - Alpaca keys (default price source)
  - `FMP_API_KEY` - FMP key (first fallback; also `SQA::FMP` fundamentals)
  - `AV_API_KEY` or `ALPHAVANTAGE_API_KEY` - Alpha Vantage key (optional)
  - Custom config via `SQA::Config.new(data_dir: '...')`

### DataFrame Implementation
- Pure Ruby: columns live in `SQA::DataFrame::Table` (`lib/sqa/data_frame/table.rb`), each column a `SQA::DataFrame::Series`. No native extension (`polars-df` was removed).
- Tables are immutable; `sort`, `filter { |row| ... }`, `unique`, `vstack`, `rename`, `with_columns` each return a new Table
- Custom statistics via `lite-statistics` gem monkey patches on Arrays
- **Always** prefer column-based operations over row iterations for performance
- Access the underlying Table via the `.data` attribute

### Technical Indicators
- **All indicators** provided by separate `sqa-tai` gem
- `sqa-tai` wraps TA-Lib C library (industry standard)
- Access via `SQAI.indicator_name(prices, options)` or `SQA::TAI.indicator_name(...)`
- 150+ indicators available: SMA, EMA, RSI, MACD, Bollinger Bands, ADX, ATR, etc.
- See: https://github.com/MadBomber/sqa-tai

### Data Ordering (CRITICAL)
**TA-Lib Requirement**: Arrays MUST be in **OLDEST-FIRST** (ascending chronological) order
- Index [0] = oldest data point
- Index [last] = newest/most recent data point
- This applies to ALL TA-Lib indicators

**SQA Implementation**:
- ✅ CSV files stored in **ASCENDING order** (oldest-first) for TA-Lib compatibility
- ✅ DataFrames maintain ascending order after updates
- ✅ `.to_a` extracts arrays ready for TA-Lib (no reversal needed)
- ✅ `concat_and_deduplicate!` sorts ascending by default
- ⚠️ Alpha Vantage API returns data newest-first, but SQA automatically sorts to ascending

**Example**:
```ruby
prices = stock.df["adj_close_price"].to_a
# => [100.0, 101.5, 103.2, ...]  (oldest to newest - ready for TA-Lib)

rsi = SQAI.rsi(prices, period: 14)  # Correct order, no reversal needed
```

### Testing Approach
- Minitest framework in `/test/` directory
- SimpleCov for coverage reporting
- Test data fixtures in `test/test_helper.rb`
- **Note:** Indicator tests may need updates after migrating to sqa-tai (different return values)

## Development Guidelines

### When Adding New Strategies
1. Create new file in `lib/sqa/strategy/`
2. Define class under `SQA::Strategy::` namespace
3. Implement `self.trade(vector)` class method
4. Return `:buy`, `:sell`, or `:hold`
5. Add corresponding test in `test/strategy/`

**Example:**
```ruby
class SQA::Strategy::MyStrategy
  def self.trade(vector)
    # vector is an OpenStruct with indicator values
    if vector.rsi < 30
      :buy
    elsif vector.rsi > 70
      :sell
    else
      :hold
    end
  end
end
```

### Working with DataFrames
- Pull a column out once with `df["col"].to_a` and work on the Array
- Avoid Ruby loops over rows for performance
- Leverage vectorized operations
- Example: `df.data["close_price"]` returns an `SQA::DataFrame::Series` (Enumerable; `.to_a` for an Array)

### Working with Stock Metadata (DataFrame::Data)
- **Purpose**: Stores stock metadata separate from price/volume DataFrame
- **Attributes**: ticker, name, exchange, source, indicators, overview
- **Dual initialization**:
  - From hash: `SQA::DataFrame::Data.new(JSON.parse(json_string))`
  - From keywords: `SQA::DataFrame::Data.new(ticker: 'AAPL', source: :fmp, indicators: {})`
- **JSON serialization**: `data.to_json` for persistence
- **Used by**: `SQA::Stock` to persist metadata in `~/sqa_data/ticker.json`
- **File location**: `lib/sqa/data_frame/data.rb`

### Working with Indicators
- **Do NOT add indicators to SQA** - contribute to `sqa-tai` gem instead
- Use indicators: `SQAI.sma(prices_array, period: 20)`
- All indicators work on Ruby Arrays, not DataFrames
- Extract price array first: `prices = stock.df["close_price"].to_a`

### API Integration
- New data sources go in `lib/sqa/data_frame/`
- Follow existing adapter pattern (see `fmp.rb`, `yahoo_finance.rb`, `alpha_vantage.rb`); for plain daily OHLCV, `extend DailyPriceSource`
- Handle rate limiting and errors gracefully (raise `ApiError` for source errors so `SQA::Stock`'s fallback can catch them)
- Return an `SQA::DataFrame` (build it from an array of row hashes or a hash of column arrays)

### Adding New Data Sources
1. Create `lib/sqa/data_frame/my_source.rb`
2. Define class `SQA::DataFrame::MySource`
3. Implement `self.recent(ticker, **options)` method
4. Return an `SQA::DataFrame` with SQA's canonical column names
5. Add mapping for column names if needed
6. Add `:my_source` to `SQA::Stock::SOURCES` (`SQA::Stock.new` rejects any other source) and define `TRANSFORMERS`

## Critical Constraints

- This is an **EDUCATIONAL tool** - maintain clear disclaimers
- Do NOT remove financial risk warnings from README or docs
- **No CLI** - this is a library, not a command-line application
- Performance matters - prefer vectorized DataFrame operations
- Maintain backward compatibility with existing data file formats
- API keys from environment variables only (no api_key_manager)

### Testing Guidelines
- All new features should have corresponding tests in `/test/`
- Integration tests require `RUN_INTEGRATION_TESTS=1` environment variable
- Use `skip` for tests requiring network access or long runtimes
- Portfolio, Backtest, Stream have comprehensive test coverage
- GP and StrategyGenerator tests available but skipped by default (long running)

## File Structure

```
lib/
├── api/
│   └── alpha_vantage_api.rb       # Alpha Vantage API client (462 lines)
├── patches/
│   └── string.rb                   # String helpers (camelize, constantize, underscore)
└── sqa/
    ├── backtest.rb                 # ✨ NEW: Backtesting framework (345 lines)
    ├── config.rb                   # Configuration management (myway_config-based)
    ├── config/
    │   └── defaults.yml            # Bundled config schema + defaults
    ├── data_frame.rb               # DataFrame (wraps data_frame/table.rb, a pure-Ruby columnar table)
    ├── data_frame/
    │   ├── alpaca.rb               # Alpaca Market Data adapter (default source, batch-capable)
    │   ├── alpha_vantage.rb        # Alpha Vantage data adapter
    │   ├── daily_price_source.rb   # Shared .recent template mixin (Fmp/Stooq)
    │   ├── data.rb                 # Stock metadata storage class (93 lines)
    │   ├── fmp.rb                  # FMP price adapter (first fallback)
    │   ├── stooq.rb                # Stooq adapter (blocked by JS bot challenge)
    │   └── yahoo_finance.rb        # Yahoo Finance chart-JSON adapter (fallback)
    ├── errors.rb                   # Error classes
    ├── fmp.rb                      # FMP company-fundamentals client (SQA::FMP)
    ├── ensemble.rb                 # ✨ NEW: Strategy combination and voting (358 lines)
    ├── fpop.rb                     # ✨ NEW: Future Period Loss/Profit analysis (243 lines)
    ├── gp.rb                       # ✨ NEW: Genetic programming (259 lines, COMPLETE)
    ├── indicator.rb                # Delegates to sqa-tai gem
    ├── init.rb                     # Module initialization
    ├── market_regime.rb            # ✨ NEW: Market regime detection (176 lines)
    ├── multi_timeframe.rb          # ✨ NEW: Multi-timeframe analysis (398 lines)
    ├── pattern_matcher.rb          # ✨ NEW: Pattern similarity search (567 lines)
    ├── portfolio.rb                # ✨ NEW: Portfolio management (265 lines, COMPLETE)
    ├── portfolio_optimizer.rb      # ✨ NEW: Portfolio optimization (389 lines)
    ├── risk_manager.rb             # ✨ NEW: Risk management (566 lines)
    ├── seasonal_analyzer.rb        # ✨ NEW: Seasonal pattern discovery (185 lines)
    ├── sector_analyzer.rb          # ✨ NEW: Sector analysis with KBS (242 lines)
    ├── stock.rb                    # Stock class with data management
    ├── strategy.rb                 # Strategy framework
    ├── strategy/
    │   ├── bollinger_bands.rb      # ✨ NEW: Bollinger Bands strategy
    │   ├── common.rb               # Shared strategy utilities
    │   ├── consensus.rb            # Consensus from multiple strategies
    │   ├── ema.rb                  # EMA-based strategy
    │   ├── kbs_strategy.rb         # ✨ NEW: RETE-based KBS (454 lines)
    │   ├── macd.rb                 # ✨ NEW: MACD crossover strategy
    │   ├── mp.rb                   # Market Profile strategy
    │   ├── mr.rb                   # Mean Reversion strategy
    │   ├── random.rb               # Random signals (testing)
    │   ├── rsi.rb                  # RSI-based strategy
    │   ├── sma.rb                  # SMA-based strategy
    │   ├── stochastic.rb           # ✨ NEW: Stochastic oscillator strategy
    │   └── volume_breakout.rb      # ✨ NEW: Volume breakout strategy
    ├── stream.rb                   # ✨ NEW: Real-time price streaming (343 lines)
    ├── strategy_generator.rb       # ✨ NEW: Pattern discovery (690 lines)
    ├── ticker.rb                   # Ticker validation
    └── version.rb                  # Version constant

examples/
├── README.md                       # Comprehensive examples guide
├── 01_basic_usage.rb          # Core API intro: setup, indicators, portfolio, dataframe, backtest
├── 02_strategy_generator.rb   # Pattern mining
├── 03_genetic_programming.rb  # GP parameter evolution
├── 04_kbs_strategy.rb         # RETE rule-based trading
├── 05_realtime_stream.rb      # Live price processing
├── 06_fpop_analysis.rb        # FPL analysis utilities (191 lines)
├── 07_pattern_context.rb      # Context-aware patterns (280 lines)
├── 08_advanced_features.rb    # All advanced features demo (396 lines)
├── 09_dividend_quality_screener.rb  # Dividend quality/risk ranking demo
├── 10_strategy_lab.rb         # SQA::Lab: validated backtest (offline synthetic data or a ticker)
└── sqa-example.db             # Market store the examples read (AAPL AMZN F GOOGL MSFT NVDA TSLA)

test/
├── backtest_test.rb                # ✨ NEW: Backtest tests
├── ensemble_test.rb                # ✨ NEW: Ensemble methods tests (109 lines, 12 tests)
├── fpop_test.rb                    # ✨ NEW: FPL analysis tests (154 lines)
├── gp_test.rb                      # ✨ NEW: Genetic programming tests
├── market_regime_test.rb           # ✨ NEW: Market regime tests (165 lines)
├── multi_timeframe_test.rb         # ✨ NEW: Multi-timeframe tests (77 lines, 7 tests)
├── pattern_context_test.rb         # ✨ NEW: Pattern context tests (177 lines)
├── pattern_context_integration_test.rb  # ✨ NEW: Integration tests (342 lines)
├── pattern_matcher_test.rb         # ✨ NEW: Pattern matching tests (155 lines, 15 tests)
├── portfolio_test.rb               # ✨ NEW: Portfolio tests
├── portfolio_optimizer_test.rb     # ✨ NEW: Portfolio optimization tests (122 lines, 10 tests)
├── risk_manager_test.rb            # ✨ NEW: Risk management tests (183 lines, 22 tests)
├── seasonal_analyzer_test.rb       # ✨ NEW: Seasonal analysis tests (203 lines)
├── sector_analyzer_test.rb         # ✨ NEW: Sector analysis tests (162 lines)
├── stream_test.rb                  # ✨ NEW: Stream processor tests
├── strategy_generator_test.rb      # ✨ NEW: Strategy generator tests
├── data_frame_test.rb              # DataFrame tests
├── config_test.rb                  # Config (myway_config) tests
├── fmp_test.rb                     # SQA::FMP fundamentals client tests
├── data_frame/
│   ├── alpha_vantage_test.rb       # Alpha Vantage adapter tests
│   ├── fmp_test.rb                 # Fmp price adapter tests
│   ├── stooq_test.rb               # Stooq adapter tests
│   └── yahoo_finance_test.rb       # Yahoo Finance adapter tests
├── test_helper.rb                  # Test configuration
└── indicator/                      # Indicator tests (legacy, may need updates)
```

**Line Counts:**
- Core: ~2,000 lines (DataFrame, Stock, Strategy framework)
- Advanced Features: ~5,428 lines (13 advanced modules)
  * Pattern Context System: 1,089 lines (FPOP, MarketRegime, SeasonalAnalyzer, SectorAnalyzer)
  * Trading Infrastructure: 867 lines (Portfolio, Backtest, Stream)
  * Intelligence: 1,403 lines (GP, KBS, StrategyGenerator)
  * New Advanced Features: 2,278 lines (RiskManager, PortfolioOptimizer, Ensemble, MultiTimeframe, PatternMatcher)
- Tests: ~2,650 lines (17 test files, 132+ tests)
- Examples: ~2,250 lines (8 comprehensive examples)
- Total: ~12,328 lines

## Common Gotchas

1. **DataFrame vs Table**: `df` is SQA::DataFrame, `df.data` is SQA::DataFrame::Table (pure Ruby)
2. **Indicators need Arrays**: Extract data with `.to_a` before passing to indicators
3. **No CLI commands**: Previous CLI functionality has been removed
4. **Indicators in separate gem**: Technical indicators are in `sqa-tai`, not SQA
5. **API key format changed**: Use `AV_API_KEY` not `AV_API_KEYS` (singular)
6. **Strategies need OpenStruct**: Pass data to strategies as OpenStruct with named fields
7. **Two FMP classes**: `SQA::DataFrame::Fmp` (price history, camelized from `:fmp`) vs `SQA::FMP` (company fundamentals) — different files, different purposes
8. **Default source is `:alpaca`**: needs `APCA_API_KEY_ID` + `APCA_API_SECRET_KEY`; falls back to FMP, Yahoo Finance (no key), then Alpha Vantage, automatically on failure

## Advanced Features Quick Reference

### Portfolio Management
```ruby
portfolio = SQA::Portfolio.new(initial_cash: 10_000, commission: 1.0)
portfolio.buy('AAPL', shares: 10, price: 150.0)
portfolio.sell('AAPL', shares: 5, price: 160.0)
portfolio.value({ 'AAPL' => 165.0 })
```

### Backtesting
```ruby
backtest = SQA::Backtest.new(stock: stock, strategy: SQA::Strategy::RSI)
results = backtest.run
puts "Return: #{results.total_return}%, Sharpe: #{results.sharpe_ratio}"
```

### Strategy Generator
```ruby
gen = SQA::StrategyGenerator.new(stock: stock, min_gain_percent: 10.0)
patterns = gen.discover_patterns
strategy = gen.generate_strategy(pattern_index: 0)
```

### Genetic Programming
```ruby
gp = SQA::GeneticProgram.new(stock: stock, population_size: 50)
gp.define_genes(rsi_period: (7..30).to_a)
gp.fitness { |genes| backtest_with(genes).total_return }
best = gp.evolve
```

### Knowledge-Based Strategy
```ruby
strategy = SQA::Strategy::KBS.new(load_defaults: false)
strategy.add_rule :my_rule do
  on :rsi, { level: :oversold }
  on :macd, { crossover: :bullish }
  perform { assert(:signal, { action: :buy }) }
end
```

### Real-Time Streaming
```ruby
stream = SQA::Stream.new(ticker: 'AAPL', strategies: [SQA::Strategy::RSI])
stream.on_signal { |signal, data| execute_trade(signal, data) }
stream.update(price: 150.25, volume: 1_000_000)
```

### FPL Analysis
```ruby
# Basic FPL calculation
prices = stock.df["adj_close_price"].to_a
fpl_data = SQA::FPOP.fpl(prices, fpop: 10)
# => [[min_delta, max_delta], ...]

# Comprehensive analysis
analysis = SQA::FPOP.fpl_analysis(prices, fpop: 10)
puts "Risk: #{analysis[:risk]}%, Direction: #{analysis[:direction]}"

# Filter high-quality opportunities
filtered = SQA::FPOP.filter_by_quality(
  analysis,
  min_magnitude: 5.0,
  max_risk: 25.0,
  directions: [:UP]
)
```

### Market Regime Detection
```ruby
# Detect current regime
regime = SQA::MarketRegime.detect(stock)
puts "Regime: #{regime[:type]}"  # => :bull, :bear, or :sideways
puts "Volatility: #{regime[:volatility]}"  # => :low, :medium, :high

# Get regime history
history = SQA::MarketRegime.detect_history(stock, window: 60)

# Split data by regime
splits = SQA::MarketRegime.split_by_regime(stock)
bull_periods = splits[:bull]
```

### Seasonal Analysis
```ruby
# Analyze seasonal patterns
seasonal = SQA::SeasonalAnalyzer.analyze(stock)
puts "Best months: #{seasonal[:best_months]}"  # => [10, 11, 12]
puts "Best quarters: #{seasonal[:best_quarters]}"  # => [4, 1]

# Filter for Q4 only
q4_data = SQA::SeasonalAnalyzer.filter_by_quarters(stock, [4])
```

### Sector Analysis
```ruby
analyzer = SQA::SectorAnalyzer.new
analyzer.add_stock('AAPL', sector: :technology)
analyzer.add_stock('MSFT', sector: :technology)

# Detect sector regime
tech_stocks = ['AAPL', 'MSFT'].map { |t| SQA::Stock.new(ticker: t) }
regime = analyzer.detect_sector_regime(:technology, tech_stocks)

# Find sector-wide patterns
patterns = analyzer.discover_sector_patterns(:technology, tech_stocks)
```

### Context-Aware Pattern Discovery
```ruby
# Discover patterns with context
generator = SQA::StrategyGenerator.new(stock: stock, fpop: 10)
patterns = generator.discover_context_aware_patterns(
  analyze_regime: true,
  analyze_seasonal: true,
  sector: :technology
)

# Walk-forward validation
validated = generator.walk_forward_validate(
  train_size: 250,
  test_size: 60
)

# Runtime validation
pattern = patterns.first
valid = pattern.context.valid_for?(
  date: Date.today,
  regime: :bull,
  sector: :technology
)
```

### Risk Management
```ruby
# Value at Risk
returns = prices.each_cons(2).map { |a, b| (b - a) / a }
var_95 = SQA::RiskManager.var(returns, confidence: 0.95, method: :historical)
cvar_95 = SQA::RiskManager.cvar(returns, confidence: 0.95)

# Position sizing
position = SQA::RiskManager.kelly_criterion(
  win_rate: 0.60,
  avg_win: 0.10,
  avg_loss: 0.05,
  capital: 10_000
)

# Risk metrics
sharpe = SQA::RiskManager.sharpe_ratio(returns)
sortino = SQA::RiskManager.sortino_ratio(returns)
dd = SQA::RiskManager.max_drawdown(prices)
```

### Portfolio Optimization
```ruby
# Multiple stocks returns
returns_matrix = stocks.map do |stock|
  stock.df["adj_close_price"].to_a.each_cons(2).map { |a, b| (b - a) / a }
end

# Maximum Sharpe
max_sharpe = SQA::PortfolioOptimizer.maximum_sharpe(returns_matrix)
# => { weights: [0.4, 0.3, 0.3], sharpe: 1.5, return: 0.12, volatility: 0.15 }

# Minimum variance
min_var = SQA::PortfolioOptimizer.minimum_variance(returns_matrix)

# Multi-objective
multi = SQA::PortfolioOptimizer.multi_objective(
  returns_matrix,
  objectives: { maximize_return: 0.4, minimize_volatility: 0.3, minimize_drawdown: 0.3 }
)
```

### Ensemble Strategies
```ruby
# Create ensemble
ensemble = SQA::Ensemble.new(
  strategies: [SQA::Strategy::RSI, SQA::Strategy::MACD],
  voting_method: :majority
)

# Get ensemble signal
signal = ensemble.signal(vector)  # => :buy, :sell, or :hold

# Rotate based on market
selected = ensemble.rotate(stock)
```

### Multi-Timeframe Analysis
```ruby
# Create analyzer
mta = SQA::MultiTimeframe.new(stock: stock)

# Check trend alignment
alignment = mta.trend_alignment
# => { daily: :up, weekly: :up, monthly: :up, aligned: true, direction: :bullish }

# Multi-timeframe signal
signal = mta.signal(
  strategy_class: SQA::Strategy::RSI,
  higher_timeframe: :weekly,
  lower_timeframe: :daily
)

# Find strong support/resistance
levels = mta.support_resistance(tolerance: 0.02)
```

### Pattern Similarity Search
```ruby
# Create matcher
matcher = SQA::PatternMatcher.new(stock: stock)

# Find similar patterns
similar = matcher.find_similar(lookback: 10, num_matches: 5, method: :euclidean)
# => [{ distance: 0.05, future_return: 0.12, pattern: [...] }, ...]

# Forecast based on similar patterns
forecast = matcher.forecast(lookback: 10, forecast_periods: 5)
# => { forecast_price: 155.0, forecast_return: 0.03, confidence_interval_95: [150, 160] }

# Detect chart patterns
patterns = matcher.detect_chart_pattern(:double_top)
```

## Quick Reference

```ruby
require 'sqa'

# Initialize
SQA.init

# Load stock data
stock = SQA::Stock.new(ticker: 'AAPL')

# Get price array
prices = stock.df["adj_close_price"].to_a

# Calculate indicators
sma = SQAI.sma(prices, period: 20)
rsi = SQAI.rsi(prices, period: 14)

# Execute strategies
require 'ostruct'
vector = OpenStruct.new(rsi: rsi.last, prices: prices)

strategy = SQA::Strategy.new
strategy.add SQA::Strategy::RSI
signals = strategy.execute(vector)  # => [:buy, :sell, :hold]
```
