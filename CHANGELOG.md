## [Unreleased]

## [0.0.41] - 2026-12-21

### Added
- `SQA::Refresh` brings daily prices in the market store up to date and
  prints nothing: `run` returns (and yields) one `SQA::Refresh::Outcome` per
  ticker. By default stale tickers are fetched from Alpaca in batches (one
  `.recent_many` call per newest-stored date, up to 100 tickers a request);
  `SQA::Refresh::Rotating` deals tickers one at a time to the sources in
  turn (`sources:`), dropping a source after a rate limit or used-up quota
  (`on_drop:` hears about it). Tickers already holding the last completed
  session are skipped; tickers with no prices are downloaded in full.
  `tickers:` defaults to every stored stock. Moved here from `sqa-cli`'s
  `sqa refresh`, so other programs (sqa-advisor) can refresh the store too.
- `SQA::Correlation`: Pearson correlation of daily close-to-close returns
  read from the market store, on the dates both tickers traded.
  `.between(a, b, days:)` compares two tickers; `.against(ticker, tickers:, days:)`
  compares one with every other stored stock (or those named), least
  correlated first, leaving out any that share fewer than 80% of the `days`
  (default 120).
- `SQA::Screener`, a stock screener over the market store.
  `SQA::Screener.run('rsi_14 < 30 AND close > sma_200', order: 'rsi_14')`
  returns one Hash per ticker whose latest bar meets the condition. The
  condition and order are SQLite expressions; their bare names are prices
  or TA-Lib indicators (`<function>[_<option>...][_<output>][_<series>][_prev[N]]`,
  e.g. `macd_12_26_9_hist`, `sma_20_volume`, `max_252_high`, `sma_50_prev`),
  resolved through TA-Lib's own function descriptions so any single-series
  or OHLCV function works with no code of its own. Each distinct TA-Lib
  call runs once per ticker over its newest `bars:` (default 500); the rows
  are evaluated in a private in-memory SQLite table, so `sqa.db` is only
  read. Options: `limit:`, `columns:`, `tickers:`, `as_of:`, `stale:`
  (`:skip` drops tickers with an older latest bar), `store:`. See
  `docs/advanced/screener.md`.
- `SQA::Screener.named(name, **overrides)` builds a screener from a screen
  saved by name in `screens.yml` (`$XDG_CONFIG_HOME/sqa/` or
  `~/.config/sqa/`, beside `sqa.yml`; `path:` reads another file). A screen
  holds a `description` and the screener's `where`, `order`, `limit` and
  `columns`; keywords given to `named` replace them or choose the universe.
  `SQA::Screener::Library` reads the file (`#names`, `#fetch` returning a
  `Screen`), raising `ArgumentError` on a missing file or an unknown key and
  `KeyError` on an unknown name.
- `SQA::Screener#save(name, description:, path:, replace:)` saves a screener
  (condition, order, limit and the columns asked for) as a named screen in
  the screens file. It is added as text at the end, so the file's comments
  and other screens are kept; `replace: true` swaps only that screen's lines.
  The result is checked by loading it before it replaces the file, a missing
  file is created, and `#to_screen` returns the `Screen` without writing.
  `SQA::Screener::ScreensFile` does the writing. `Library` now reports a
  file that is not valid YAML as an `ArgumentError`.
- `SQA.config.screens_file` (`SQA_SCREENS_FILE`, or `screens_file:` in
  `sqa.yml`; a leading `~` is expanded) points `SQA::Screener.named` and
  `SQA::Screener::Library` at a screens file outside the XDG config
  directory. Unset by default, which keeps `screens.yml` there.
- `SQA::Store::Market#prices` takes `limit:`, keeping only the newest rows
  (still returned oldest first).
- `SQA::Finviz`, a reader for Finviz's public quote page
  (`finviz.com/stock?t=TICKER&p=d`). `SQA::Finviz.quote(ticker)` returns a
  `Finviz::Quote` with company name, sector, industry, country, cap and
  exchange, description, about 80 snapshot figures as Finviz shows them
  (short float and interest, insider and institutional ownership, analyst
  recommendation and target price, forward P/E, EPS estimates, earnings
  date, beta, ...; `Quote#number(key)` reads one as a Float), peers, ETFs
  holding the stock, analyst rating changes, insider transactions and news
  headlines. No key. Finviz has no free API, so this parses HTML
  (`Finviz::Parser` names every selector it depends on) and raises
  `ApiError` when the page layout is not one it knows. One request per
  ticker an hour (`max_age:` overrides), at least a second between
  requests, and a 15-minute pause after HTTP 403/429 (`RateLimitError`).
  Adds a runtime dependency on `nokogiri`.
- `SQA::WallStreetZen`, a reader for wallstreetzen.com's public pages. No
  key, and no HTML parsing: each page carries its data as react_on_rails
  props JSON, which `WallStreetZen::Parser` extracts and normalizes
  (snake_case Symbol keys, number strings as Integers or Floats, ISO dates as Dates,
  epoch-millisecond timestamps as UTC Times). `company(ticker)` resolves a
  ticker (share classes such as `BRK.B` included) through the site's search
  API; `page(ticker, name)` reads the overview, forecast, ownership,
  dividends, earnings, revenue or statistics page; `section(ticker, name)`
  one named part of them (analyst ratings, insider trades, top shareholders,
  EPS and revenue forecasts, weekly prices with fair value, ...);
  `zen_rating(ticker)` the Zen Rating as a recommendation (`:strong_buy`
  through `:strong_sell`, in place of its A-F letter), its A-F component
  grades, and the Zen Score with its five 0-100 category scores;
  `analyst(slug)` one analyst's ranking, best and worst calls and coverage;
  `analysts(page)` the ranking of about 5,600 analysts. Signed out, the
  newest few analyst ratings per stock arrive `locked: true` without names.
  Same manners as Finviz: one request per page an hour, a second between
  requests, a 15-minute pause after HTTP 403/429.
- `SQA::Polite`, the request pacing, refusal cooldown and status handling
  that `SQA::Finviz` and `SQA::WallStreetZen` share (`Finviz::STATUSES` gave
  way to `Finviz::REDIRECTS`; Finviz's behaviour and messages are unchanged).

## [0.0.40] - 2026-12-20

### Added
- `SQA::FMP` statement and rate endpoints for `sqa-fv`: `income_statement`,
  `balance_sheet` and `cash_flow` (`statement(kind, ticker, limit:, period:)`,
  annual by default, newest first), and `treasury_rates`.
- `SQA::DataFrame::Alpaca`, a price source for Alpaca's Market Data API
  (`source: :alpaca`). The free Basic plan gives full-market daily bars
  back to 2016 up to the last close. Credentials come from
  `APCA_API_KEY_ID` and `APCA_API_SECRET_KEY` (`SQA.alpaca_key_id`,
  `SQA.alpaca_secret_key`). `Alpaca.recent_many(tickers, from_date:)`
  fetches up to 100 tickers per request. Bars are split-adjusted; HTTP 429
  raises `RateLimitError`.
- Fewer requests to price sources, so Yahoo Finance rate-limits less:
  - `SQA::Stock` asks for new bars only when the store lacks the last
    completed trading session (`SQA::MarketCalendar.last_completed_session`:
    weekdays, 30 minutes after the 4 pm New York close, daylight saving
    aware). Weekends, evenings and the hours before the close no longer
    trigger a request.
  - Each answered request is recorded in `sqa.db` (new `price_checks` table,
    schema version 2, added to existing files on open), and a ticker is not
    asked again within `price_recheck_minutes` (default 30; 0 disables), by
    any program sharing the database. This also covers exchange holidays.
  - After Yahoo answers 429 Too Many Requests, to a chart or crumb request,
    `SQA::DataFrame::YahooFinance` makes no Yahoo request (handshake
    included) for 15 minutes (`RATE_LIMIT_COOLDOWN`) and raises the new
    `RateLimitError` (an `ApiError`) at once, so `SQA::Stock` uses its
    stored bars or moves to the next source.

### Changed
- `SQA::Stock`'s default source is now `:alpaca` instead of `:fmp`, and
  `FALLBACK_SOURCES` is `%i[fmp yahoo_finance alpha_vantage]`: a new ticker
  is downloaded from Alpaca, then FMP, Yahoo Finance and Alpha Vantage in
  turn. Without Alpaca keys the download moves straight on to FMP.
  Existing tickers are updated from the source passed to `.new` (now
  Alpaca by default); without Alpaca keys pass `source: :fmp` to keep
  updating from FMP. `FALLBACK_SOURCE` (deprecated) is now `:fmp`.

### Fixed
- `SQA::Stock`: when a new ticker's requested source failed and the Yahoo
  fallback succeeded, the ticker was still recorded under the failed
  source, so later updates asked that source again. The fallback is now
  adopted as the ticker's source, in memory and in the store
  (`Stock#adopt_source`).
- `SQA::Stock` wrote a ticker's `stocks` row before fetching its prices, so
  a failed first fetch left a row with no prices that pinned the ticker to
  the failed source. The row is now written with the first prices, and a
  row without prices is treated as a new ticker.
- `SQA::DataFrame::AlphaVantage` retried a refused `outputsize=full` request
  immediately, tripping the free tier's one-request-per-second limit; it
  now waits `RETRY_PAUSE` (1.2 s) first.
- `SQA::Backtest` raised `undefined method 'first' for an instance of Symbol`
  for a strategy whose `#execute` returns a single signal, as
  `SQA::Strategy::KBS` does. It now accepts one signal or an array.

### Changed
- `SQA::Stock::FALLBACK_SOURCES` (`:yahoo_finance`, then `:alpha_vantage`)
  replaces the single `FALLBACK_SOURCE` (kept as an alias for the first).
  When every source fails, the error lists each source's reason.
- **Removed the `polars-df` dependency.** `SQA::DataFrame` now keeps its
  columns in the pure-Ruby `SQA::DataFrame::Table` / `SQA::DataFrame::Series`
  (`lib/sqa/data_frame/table.rb`), so the gem has no native DataFrame
  extension and installs on Rubies Polars has no binary for. `df.data` is a
  `Table`, not a `Polars::DataFrame`: `[]`, `columns`, `height`, `width`,
  `shape`, `rows`, `with_columns`, `rename`, `vstack`, `unique`, `sort`,
  `head`, `tail` and `write_csv` are kept; `filter` takes a block
  (`filter { |row| ... }`) instead of a `Polars.col` expression, and other
  Polars-only methods are gone. `Series#map_elements` passes nils through
  untouched, as Polars did.
- `SQA::SectorAnalyzer` keeps its per-sector KBS databases in
  `<data_dir>/sectors` by default (`SectorAnalyzer.default_db_dir`) instead
  of `/tmp/sqa_sectors`, so they follow `SQA_DATA_DIR`.

### Added
- **`SQA::Lab`** — a strategy research workflow that validates a backtest
  instead of just running it: target-weight engine with next-open fills and
  a non-zero default per-side cost (`Backtest`, `Pnl`, `Costs`, `Stats`,
  `Trades`), look-ahead test (`Lookahead`), Monte Carlo permutation test
  (`Mcpt`), parameter scan with plateau pick (`ParamScan`), stitched
  walk-forward with efficiency (`WalkForward`), execution sensitivity
  (`Sensitivity`), regimes, protective exits (`Exits`), ready-made signals
  (`Signals`), quality gates with a PASS/CAUTION/FAIL verdict (`Quality`),
  a Markdown report (`Report`), strategy allocation with a random-portfolio
  benchmark (`Allocator`, `Benchmark`) and a paper-trading account with an
  audit log and a kill switch only a named human can clear (`Paper`).
  Entry point: `SQA::Lab.evaluate`. See `docs/advanced/strategy-lab.md` and
  `examples/10_strategy_lab.rb`. Ideas adapted from Blave Agent (Apache-2.0).
- **FMP (Financial Modeling Prep) price adapter** (`SQA::DataFrame::Fmp`):
  daily OHLCV history via FMP's `/stable/historical-price-eod/full` endpoint.
  Free tier allows ~250 requests/day and ~5 years of history (vs Alpha
  Vantage's 25/day). Reads `FMP_API_KEY` from the environment.
- **`SQA::DataFrame::DailyPriceSource`** mixin: shared
  `recent(ticker, full:, from_date:)` template for plain daily-OHLCV sources
  (extended by both the FMP and Stooq adapters).
- Automatic **Yahoo Finance fallback** in `SQA::Stock`: if the requested
  source's fresh fetch fails (rate limit, missing key, network), the stock
  retries against `SQA::Stock::FALLBACK_SOURCE` (`:yahoo_finance`).
- Config file loading tests (YAML/JSON/TOML + `~` expansion) are now active
  — they were previously skipped with an inaccurate "requires write access"
  reason.
- **SQLite-backed stores** (`SQA::Store`, `::Store::Market`,
  `::Store::Portfolio`, `::Store::Importer`): market data and portfolios now
  persist in `sqa.db` / `portfolio.db` instead of per-ticker CSV/JSON files,
  with legacy-file adoption on first access, real/simulated/watchlist
  portfolio kinds, and an indexed `SQA::Ticker` table (b185b83).
- Price-fetch command-line utilities `bin/sqa-recent-prices`,
  `bin/sqa-summary`, and `bin/sqa-yf-fetch` (7411d07).

### Changed
- Alpha Vantage and STOOQ requests now build their query strings from a Faraday params hash, matching the FMP adapter.
- **`SQA::Stock` default source is now `:fmp`** (was `:alpha_vantage`).
- **`SQA::DataFrame::YahooFinance` rewritten** to call Yahoo's undocumented
  `chart` JSON API (cookie/crumb handshake, honoring `YF_COOKIE`/`YF_CRUMB`)
  instead of scraping the long-removed HTML history table.
- **Configuration rebuilt on `myway_config`**: `SQA::Config` now subclasses
  `MywayConfig::Base`, sourcing values (lowest→highest precedence) from
  bundled defaults (`lib/sqa/config/defaults.yml`) → XDG user config →
  project config → `SQA_*` env vars → programmatic overrides, while keeping
  the historical public API (legacy key translation, boolean coercion,
  `from_file`/`dump_file`).
- Alpha Vantage adapter now detects free-tier `outputsize=full` premium
  errors and transparently falls back to compact (~100 trading days).
- Project renamed from "Simple Qualitative Analysis" to **"Stock Qualitative
  Analysis"** across the README, docs, examples, and gemspec (7411d07).
- Dependencies: dropped `alphavantage` and `ruby_llm-mcp`; pinned
  `sqa-tai ~> 0.4` and `ruby_llm >= 2.0` (7411d07); added `sqlite3 ~> 2.0`
  to back the new stores (b185b83).

### Fixed
- `SQA::Stock.new` raises `SQA::BadParameterError` listing `SOURCES` for an unknown `source:` instead of a `NameError`.
- `SQA::RiskManager.sortino_ratio` now averages squared downside returns over
  all periods (the standard downside deviation) instead of only the losing
  periods. Reported Sortino ratios are higher than before (#67).
- README examples now match the API: `SQA.config.data_dir =` for a custom
  data directory, `Portfolio#summary` key names, `save_trades_to_csv` and the
  class method `SQA::Portfolio.load_from_csv`, backtest fractions shown as
  percentages, and real strategy classes in the market-regime example.
- `SQA::Backtest` profit factor returned `0.0` (the worst possible value)
  for a flawless zero-loss backtest; it now returns `Float::INFINITY`
  (rendered as `∞`).
- `SQA::GeneticProgram#run_generation` hardcoded a `%` suffix on generic,
  caller-defined fitness values; removed.
- `SQA::StrategyGenerator#walk_forward_validate` crashed on every iteration
  (`NoMethodError` on `#ticker`) because `create_stock_subset` set a dead
  `@ticker` ivar instead of `@data`; validation now works.
- `SQA::SectorAnalyzer#discover_sector_patterns` used the block form of
  `debug_me` with an interpolated string, which raises a `SyntaxError` in
  the current `debug_me`; switched to the string-argument form.
- Example scripts: corrected percentage scaling (values stored as 0–1
  fractions were shown 100× too small), made `06_fpop_analysis.rb`
  executable, and hardened `07_pattern_context.rb`'s sector step against a
  failed ticker fetch.
- `SQA::DataFrame::YahooFinance` now bounds chart requests with an explicit
  `period1`/`period2` window instead of `range=max`, and `ensure_daily!`
  rejects Yahoo's silently downsampled weekly/quarterly bars (7838c44).
- Guarded nil indicator values (TA-Lib warmup padding) across the strategies,
  `SQA::StrategyGenerator`, `SQA::Ensemble`, and `SQA::PatternMatcher`
  (89e02af).
- `sqa-console` crashed on Ruby 4.0+ with `cannot load such file -- irb`,
  because irb is no longer a default gem; `irb` is now a runtime dependency.
- `SQA::PatternMatcher#cluster_patterns` moved every empty cluster onto
  cluster 0's previous centroid, so k-means could lose clusters; each empty
  cluster now keeps its own previous centroid.
- `SQA::FPOP.determine_direction` returned `:FLAT` when one delta was
  exactly zero (e.g. `(0.0, 5.0)`); a window that only rises is now `:UP` and
  one that only falls is `:DOWN`, so `fpl_analysis` directions change for
  those bars (#81).
- `bin/sqa-summary --help` and its header comments now use the script's
  current name instead of the old `sqa-summary.rb` (#82).
- `SQA::Portfolio#total_return`, `#profit_loss_percent` and `SQA::PortfolioOptimizer.rebalance`'s `current_weight` returned truncated values when every input was an Integer; they now use float division (#89).
- `SQA::DataFrame#apply_transformers!` passes an inferred `return_dtype:` to Polars `map_elements`, so loading prices no longer prints a `return_dtype` warning per transformed column (#91).
- `SQA::Config` now coerces `lazy_update` to a Boolean like the other flags (#69).
- `SQA::Stock.new(source: :yahoo_finance)` works again; `SQA::DataFrame::YahooFinance::TRANSFORMERS` is defined (#70).
- `SQA::Stream.new` raises `ArgumentError` when `window_size` is below `SQA::Stream::MIN_DATA_POINTS` (30), the minimum strategies need. Callers that passed a smaller window now get an error (#73).
- `SQA::Strategy::KBS` volume facts and stochastic indicators now work with `SQA::Stream` vectors (`volumes`, and the correct `stoch` argument order) (#74).
- `SQA::RiskManager.max_drawdown` and `.kelly_criterion` use float division, so Integer inputs no longer truncate. Reported values change for Integer inputs (#75).
- `SQA::Portfolio` average cost, cost basis on sell, and `Position#profit_loss_percent` use float division. Reported values change for Integer prices (#76).
- `SQA::MultiTimeframe` handles timeframes with fewer bars than the indicator periods instead of raising (#77).

### Removed
- Unreferenced `examples/F.csv` sample data file (#71).

### CI
- GitHub Actions runs `bundle exec rake test` on Ruby 3.4 and 4.0 for pushes and pull requests to `develop` and `main`.

## [0.1.0] - 2026-09-18
- Coordinated version bump to v0.1.0 across the SQA workspace.

## [0.3.0] - 2026-07-02
- Coordinated version bump to v0.3.0 across the SQA workspace.

## [0.0.39] - 2025-11-24

### Added
- **YARD Documentation Examples**:
  - Added comprehensive usage examples to 15+ critical methods across core classes
  - `SQA::Portfolio`: Examples for `#buy`, `#sell`, `#value`, `#summary` methods
  - `SQA::Backtest`: Examples for `#run` method showing RSI strategy, custom date ranges, and equity curve access
  - `SQA::Stock`: Examples for `#update` method with API metadata fetching
  - `SQA::DataFrame`: Examples for `#concat_and_deduplicate!` and `#to_csv` methods
  - All examples demonstrate real-world usage with expected outputs

- **File Formats Documentation**:
  - Created comprehensive `docs/file_formats.md` documenting all CSV and JSON formats
  - **Portfolio Positions CSV**: Schema and usage for `save_to_csv()` / `load_from_csv()`
  - **Trade History CSV**: Schema and usage for `save_trades_to_csv()`
  - **Stock Data CSV**: OHLCV format with critical TA-Lib ordering requirements
  - **Stock Metadata JSON**: Company overview data structure
  - **Configuration Files**: YAML/TOML format documentation
  - Added to MkDocs navigation under User Guide > Core Concepts

### Changed
- **API Documentation Improvements**:
  - Regenerated all 51+ API reference markdown files with new examples
  - Examples now appear in purple Material Design admonition boxes
  - Improved discoverability of common usage patterns

## [0.0.38] - 2025-11-24

### Added
- **Integrated YARD Documentation into MkDocs**:
  - Created `bin/generate_api_docs.rb` script to convert YARD comments to markdown
  - Generates 51+ API reference markdown files in `docs/api-reference/`
  - Unified Material theme across all documentation pages
  - Auto-generated documentation includes timestamp and complete class/module information

### Changed
- **Enhanced Documentation Formatting**:
  - Markdown generation now uses Material Design admonitions (note, info, success, example)
  - Added emojis for visual hierarchy (📦 classes, 🔧 modules, 🏭 class methods, 🔨 instance methods, 📝 attributes, 🔢 constants)
  - Parameters displayed in formatted tables instead of lists
  - Return values in green success boxes with type badges
  - Usage examples in purple example boxes with proper syntax highlighting
  - Collapsible source location sections to reduce visual clutter
  - Attribute access indicators (🔄 read/write, 👁️ read-only, ✍️ write-only)

- **Simplified Rake Tasks**:
  - Consolidated documentation tasks under `docs:` namespace
  - `docs:build` - Generate API markdown from YARD + build MkDocs site
  - `docs:serve` - Serve documentation locally with live reload
  - `docs:clean` - Clean generated documentation files
  - `docs:deploy` - Deploy to GitHub Pages
  - Removed legacy tasks: `yard`, `yard_server`, `api_docs`

- **Documentation Visual Improvements**:
  - Updated `docs/index.md` with flexbox layout (logo left, features right)
  - Converted 6 mermaid diagrams to colorful SVG images with transparent backgrounds
  - High-contrast colors for better readability
  - Added namespace icons (🎯 SQA, 📊 strategies) in API index

### Dependencies
- Added `yard` and `yard-markdown` gems for API documentation generation

## [0.0.36] - 2025-11-24

### Changed
- **Phase 3 Architecture & Design Improvements**:
  - Added deprecation warning for auto-initialization at require time (will be removed in v1.0)
    - Added `SQA::Config.initialized?` class method to track initialization state
    - Warning only shows when `$VERBOSE` is set
  - `concat_and_deduplicate!` now enforces ascending order for TA-Lib compatibility
    - Warns and forces `descending: false` if `descending: true` is passed
    - Prevents silent calculation errors from incorrect data ordering
  - Extracted Faraday connection to configurable dependency in `SQA::Stock`
    - Added `ALPHA_VANTAGE_URL` constant
    - Added class methods: `connection`, `connection=`, `default_connection`, `reset_connection!`
    - Allows injection of custom connections for testing/mocking
    - Deprecated `CONNECTION` constant (will be removed in v1.0)

### Added
- **Test Coverage for Phase 3**:
  - Added 2 tests to `test/config_test.rb` for `initialized?` method
  - Added 7 tests to `test/stock_test.rb` for configurable connection
  - Updated `test/data_frame_test.rb` to verify ascending order enforcement

## [0.0.35] - 2025-11-23

### Changed
- **Phase 2 Code Quality & Best Practices**:
  - Replaced class variables (`@@var`) with class instance variables (`@var`) for thread safety
    - `SQA::init.rb`: `@@config`, `@@av_api_key` → `@config`, `@av_api_key`
    - `SQA::Ticker`: Restructured with `class << self` block, added `reset!` method
    - `SQA::Stock`: `@@top` → `@top`, added `reset_top!` method
  - Replaced `puts` statements with `debug_me` in `SQA::SectorAnalyzer`
  - Simplified `method_missing` in `SQA::DataFrame` (no longer dynamically defines methods)
  - Fixed type checking pattern in `SQA::Strategy#add` to use `is_a?` instead of `.class ==`
  - Fixed `SQA::Strategy#available` to use `.name` instead of `.to_s` (avoids pretty_please gem conflict)
  - Removed magic placeholder "xyzzy" from `SQA::Stock#create_data`

### Fixed
- **DataFrame.from_aofh**: Fixed Polars compatibility by converting to hash-of-arrays format
- **DataFrame.from_aofh**: Now properly passes `mapping:` and `transformers:` parameters
- **Ticker.valid?**: Now handles nil and empty string inputs gracefully
- **Ticker.lookup**: Now handles nil and empty string inputs gracefully

### Added
- **Test Coverage for Phase 2**:
  - New `test/ticker_test.rb` with 10 tests for Ticker class
  - New `test/strategy_test.rb` with 10 tests for Strategy class
  - Added 4 tests to `test/data_frame_test.rb` for `from_aofh` and `method_missing`
  - Added 2 tests to `test/stock_test.rb` for `reset_top!` method

## [0.0.34] - 2025-11-23

### Fixed
- **Test Suite**: Fixed 15+ pre-existing test failures
  - Fixed typo in RiskManagerTest (`var` → `cvar`)
  - Fixed Portfolio test expectations (total_cost, P&L calculation, summary keys)
  - Fixed URL trailing slash comparisons in AlphaVantage/YahooFinance tests
  - Fixed FPOP test expectation (implementation returns partial windows)
  - Fixed SectorAnalyzer symbol/string comparison
  - Fixed AlphaVantage header mapping test (timestamp, no adjusted_close)
- **PatternMatcher**: Fixed integer division bug in `pattern_quality` method
  - Added `.to_f` conversion to prevent truncation with integer inputs
- **Config Coercion**: Fixed string-to-symbol coercion for `log_level` and `plotting_library`
  - Added explicit `coerce_key` handlers

### Added
- **Portfolio**: Added `commission` to `attr_accessor` for public access
- **Error Namespacing**: Added `SQA::BadParameterError` namespace with backwards-compatible alias

### Changed
- **Phase 1 Security & Correctness** (from improvement plan):
  - Replaced shell injection vulnerability (`touch` backticks → `FileUtils.touch`)
  - Replaced deprecated `has_key?` with `key?` across codebase
  - Added `SQA::DataFetchError` and `SQA::ConfigurationError` exception classes
  - Replaced bare `rescue` clauses with specific exception types

## [0.0.33] - 2025-11-23

### Removed
- **Sinatra Example App**: Removed `examples/sinatra_app/` directory
  - Functionality moved to separate gem: [sqa_demo-sinatra](https://github.com/MadBomber/sqa_demo-sinatra)
  - Cleaner separation between library and demo application

### Added
- **Documentation**: Added links to sqa_demo-sinatra demo application
  - Updated README.md with Web Demo Application section
  - Updated docs/index.md with Demo Application section
  - Updated examples/README.md with reference to web demo
- **LLM Documentation**: Added llms.txt for AI assistant compatibility
- **Improvement Plan**: Added docs/IMPROVEMENT_PLAN.md for upcoming code quality improvements

## [0.0.32] - 2024-11-12

### Added
- **CSV Updates**: Conditional CSV updates based on timestamp
  - Only updates CSV files when new data is available
  - Improves performance by avoiding unnecessary writes

### Changed
- **DataFrame**: Removed debug_me calls from SQA::DataFrame
  - Cleaned up debugging code for production use

### Fixed
- **CSV Data Quality**: Multiple improvements to CSV data handling
  - Change CSV sort order to ascending (oldest-first) for TA-Lib compatibility
  - Prevent duplicate timestamps in CSV data files
- **DataFrame::Data**: Added missing `SQA::DataFrame::Data` class for stock metadata storage
  - Stores ticker, name, exchange, source, indicators, and overview data
  - Supports both hash initialization (JSON) and keyword arguments
  - Used by `SQA::Stock` for persisting stock metadata
  - Fixes error when loading stocks in sqa-cli gem

## [0.0.31] - 2024-11-09

### Added
- **FPOP Module**: Future Period of Performance analysis utilities for calculating future period loss/profit
- Comprehensive FPL (Future Period Loss/Profit) analysis utilities

### Fixed
- Use correct KBS DSL syntax with 'perform' instead of 'then'
- KBS syntax corrections and improvements

## [0.0.30] - 2024-11-08

### Added
- **StrategyGenerator**: Reverse-engineer profitable trades to discover patterns
  - Pattern mining from historical data
  - Strategy generation from discovered patterns
  - Comprehensive tests and documentation

## [0.0.29] - 2024-11-07

### Added
- **GeneticProgram**: Evolutionary algorithm for strategy parameter optimization
- **KBS Strategy**: RETE-based forward-chaining inference engine (454 lines)
- **Stream**: Real-time price streaming with callback support (343 lines)
- Comprehensive tests for all new modules

## [0.0.28] - 2024-11-06

### Added
- **Portfolio**: Position and trade tracking with P&L calculations (265 lines)
- **Backtest**: Strategy simulation with comprehensive performance metrics (345 lines)
- **4 New Strategies**:
  - Bollinger Bands strategy
  - MACD crossover strategy
  - Stochastic oscillator strategy
  - Volume Breakout strategy

## [0.0.27] - 2024-11-05

### Changed
- **BREAKING**: Renamed `bin/sqa` to `bin/sqa-console` for clarity

### Removed
- Removed `api_key_manager` dependency (unused)

### Documentation
- Updated README.md and CLAUDE.md to reflect current capabilities

## [0.0.26] - 2024-11-04

### Changed
- **BREAKING**: Replaced local indicator implementations with `sqa-tai` gem
  - All 150+ technical indicators now provided by separate sqa-tai gem
  - sqa-tai wraps TA-Lib C library (industry standard)
  - Access via `SQAI.indicator_name(prices, options)` or `SQA::TAI.indicator_name(...)`

### Removed
- Local indicator implementations (migrated to sqa-tai gem)

## [0.0.25] - 2024-11-03

### Changed
- **BREAKING**: Refactored SQA::DataFrame to integrate with polars-df gem
  - Replaced previous DataFrame implementation with high-performance Polars-backed version
  - 30x performance improvement for time series operations
  - Wraps Polars::DataFrame with convenience methods

### Added
- Documentation for architecture refactoring plan
- Conventional Commits specification document

### Chore
- Pruned unused gems from Gemfile
- Updated Gemfile.lock dependencies

## [0.0.24] - 2023-11-08

- replaced [tty-option gem](https://github.com/piotrmurach/tty-option) with [dry-cli gem](https://github.com/dry-rb/dry-cli)

## [0.0.1] - 2023-08-10

- Planting the Flag
