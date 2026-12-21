# SQA Examples

This directory contains comprehensive examples demonstrating the SQA (Stock Qualitative Analysis) core library. They are numbered so you can work through them in order — start with `01_basic_usage.rb`, then explore the advanced features.

## Getting Started

The examples run straight from a clone of this repository:

```bash
brew install ta-lib          # the C library behind SQA's indicators (sqa-tai)
git clone https://github.com/MadBomber/sqa.git
cd sqa
bundle install
bundle exec ruby examples/01_basic_usage.rb
```

Each example puts this clone's `lib/` first on Ruby's load path, so it runs
against the code beside it rather than any `sqa` gem installed on your
system. After `bundle install` you can launch one either way:

```bash
bundle exec ruby examples/01_basic_usage.rb   # from the repository root
cd examples && ./01_basic_usage.rb            # or directly
```

## The Example Database

The examples read market data from **`examples/sqa-example.db`**, a small
SQLite market store shipped with the repository. It holds daily price bars
for **AAPL, AMZN, F, GOOGL, MSFT, NVDA and TSLA**, plus each company's
fundamentals (beta, earnings, dividend history), so every example runs
offline with no API key.

Each example points SQA at it right after `SQA.init`:

```ruby
SQA.init
SQA.config.data_dir          = __dir__          # examples/
SQA.config.database_filename = 'sqa-example.db'
SQA.config.lazy_update       = true             # never refresh stored tickers
```

Settings made in code take precedence over `SQA_*` environment variables and
config files, so the examples never touch your own `~/sqa_data/sqa.db`.
`lazy_update` keeps the database a fixed snapshot, so the examples give the
same results every run. A ticker that is not in the database is still
fetched (from FMP when `FMP_API_KEY` is set, otherwise Yahoo Finance) and
added to it.

## Available Examples

### 1. Basic Usage (`01_basic_usage.rb`)

**The everyday building blocks — start here**

A gentle introduction to the core API, runnable out of the box:

- Setup and configuration (`SQA.init`, the example database)
- Technical indicators (SMA, EMA, RSI) via `SQAI`
- Portfolio management (buy / sell / value / summary)
- Working with `SQA::DataFrame`
- Loading real market data and running a backtest

**Run it:**
```bash
bundle exec ruby examples/01_basic_usage.rb
```

Sections 1–4 need no market data at all; section 5 loads AAPL from the example database.

---

### 2. Strategy Generator (`02_strategy_generator.rb`)

**Reverse engineer profitable trades to discover indicator patterns**

This example demonstrates how to mine historical data for profitable entry points and discover which indicator combinations were active at those times. The strategy generator:

- Scans historical data for trades that yielded ≥X% gain
- Identifies which indicators were "active" (e.g., RSI oversold, MACD bullish crossover)
- Discovers common patterns across profitable trades
- Generates trading strategies from discovered patterns
- Backtests generated strategies against traditional strategies

**Run it:**
```bash
bundle exec ruby examples/02_strategy_generator.rb
```

**Key Examples:**
- Example 1: Basic pattern discovery for 10% gains
- Example 2: Generate strategies from top patterns
- Example 3: Compare different gain thresholds (5%, 10%, 15%, 20%)
- Example 4: Short-term vs long-term patterns
- Example 5: Export patterns to CSV
- Example 6: Performance comparison of discovered vs traditional strategies
- Example 7: Aggressive pattern mining for 20%+ gains

**Output:**
- Discovered patterns with frequency, average gain, and conditions
- Generated strategy performance metrics
- CSV export of patterns
- Comparison table of strategy performance

---

### 3. Genetic Programming (`03_genetic_programming.rb`)

**Evolve optimal trading strategy parameters through natural selection**

This example shows how to use genetic algorithms to automatically find the best parameters for trading strategies. The genetic program:

- Defines parameter space (e.g., RSI period 7-30, thresholds 20-80)
- Creates random population of strategies
- Evaluates fitness through backtesting
- Evolves through selection, crossover, and mutation
- Tracks evolution history and best individuals

**Run it:**
```bash
bundle exec ruby examples/03_genetic_programming.rb
```

**What it demonstrates:**
- Evolving RSI strategy parameters (period, buy/sell thresholds)
- Tournament selection for parent choosing
- Crossover and mutation operations
- Fitness evaluation via backtesting
- Evolution history tracking

**Output:**
- Generation-by-generation evolution progress
- Best parameters found
- Fitness scores (total return %)
- Evolution history (best and average fitness per generation)

---

### 4. Knowledge-Based Strategy (`04_kbs_strategy.rb`)

**Build sophisticated rule-based trading systems with RETE forward chaining**

This example demonstrates the knowledge-based strategy system using RETE pattern matching for complex trading rules:

- Define trading rules with multiple conditions
- Forward-chaining inference engine
- Pattern matching on market conditions
- Confidence-based signal aggregation
- Custom rule creation via DSL

**Run it:**
```bash
bundle exec ruby examples/04_kbs_strategy.rb
```

**Key Examples:**
- Example 1: Using default rules (10 built-in patterns)
- Example 2: Creating custom rules
- Example 3: Backtesting KBS strategy
- Example 4: Interactive rule builder with complex conditions

**Output:**
- Trading signals with reasoning
- Working memory facts
- Rule firing explanations
- Backtest performance metrics

---

### 5. Real-Time Streaming (`05_realtime_stream.rb`)

**Process live stock price updates and generate on-the-fly trading signals**

This example shows how to build real-time trading signal systems:

- Event-driven architecture for live data
- Rolling window of recent prices
- On-demand indicator calculation
- Multi-strategy consensus signals
- WebSocket integration patterns

**Run it:**
```bash
bundle exec ruby examples/05_realtime_stream.rb
```

**Key Examples:**
- Example 1: Basic streaming setup with callbacks
- Example 2: Multi-strategy consensus
- Example 3: Accessing real-time indicators
- Example 4: Production WebSocket pattern

**Output:**
- Real-time signal notifications
- Price update monitoring
- Indicator calculations on-the-fly
- Production-ready patterns

---

### 6. FPL Analysis (`06_fpop_analysis.rb`)

**Analyze Future Period Loss/Profit to identify high-quality trading opportunities**

This example demonstrates how to use the FPL (Future Period Loss/Profit) analysis utilities to discover optimal entry points with controlled risk:

- Calculate min/max price changes over future periods
- Filter opportunities by magnitude and risk thresholds
- Identify inflection points (local minima/maxima)
- Analyze directional bias (UP, DOWN, UNCERTAIN, FLAT)
- Risk management with max FPL risk constraints

**Run it:**
```bash
bundle exec ruby examples/06_fpop_analysis.rb
```

**Key Examples:**
- Example 1: Basic FPL calculation (`SQA::FPOP.fpl`)
- Example 2: Detailed FPL analysis with risk metrics (`SQA::FPOP.fpl_analysis`)
- Example 3: Quality filtering (magnitude, risk, direction)
- Example 4: Real stock data via the DataFrame convenience method `df.fpl_analysis`, plus risk/reward ratios
- Example 5: Integration with Strategy Generator

Examples 4 and 5 run only when `RUN_INTEGRATION_TESTS=1` is set.

**Output:**
- FPL arrays (min/max deltas per price point)
- Risk metrics and directional analysis
- Filtered high-quality opportunities
- Integration with pattern discovery

---

### 7. Pattern Context System (`07_pattern_context.rb`)

**Discover context-aware trading patterns with market regime, seasonal, and sector analysis**

This comprehensive example demonstrates the Pattern Context system that addresses the reality that trading patterns are not universal - they depend on market conditions, seasonality, and sector behavior:

- **Market Regime Detection**: Identify bull/bear/sideways markets with volatility classification
- **Seasonal Analysis**: Discover calendar-dependent patterns (monthly/quarterly performance)
- **Sector Analysis**: Cross-stock pattern discovery with separate KBS blackboards per sector
- **Walk-Forward Validation**: Prevent overfitting with time-series cross-validation
- **Context-Aware Patterns**: Patterns know when they're valid (regime, season, sector)

**Run it:**
```bash
RUN_INTEGRATION_TESTS=1 bundle exec ruby examples/07_pattern_context.rb
```

Without `RUN_INTEGRATION_TESTS=1` the script only prints a skip notice.

**Key Examples:**
- Example 1: Market regime detection and history
- Example 2: Seasonal pattern analysis
- Example 3: Sector analysis with KBS blackboards
- Example 4: Context-aware pattern discovery
- Example 5: Walk-forward validation
- Example 6: Runtime pattern validation

**Output:**
- Market regime classification (bull/bear/sideways)
- Best/worst months and quarters
- Sector-wide patterns across multiple stocks
- Validated patterns that work out-of-sample
- Runtime validation results

---

### 8. Advanced Features (`08_advanced_features.rb`)

**A comprehensive tour of the advanced modules in one script**

Demonstrates the higher-level analysis and trading modules together:

- Risk management (VaR, CVaR, position sizing, Sharpe/Sortino)
- Portfolio optimization (max Sharpe, min variance, risk parity)
- Ensemble strategies (voting and rotation)
- Multi-timeframe analysis and pattern matching

**Run it:**
```bash
bundle exec ruby examples/08_advanced_features.rb
```

---

### 9. Dividend Quality & Risk Screener (`09_dividend_quality_screener.rb`)

**Rank a portfolio of dividend stocks by quality, risk, and yield**

This example screens the stocks in the example database and ranks the
dividend payers with a weighted composite score:

- Quality: payout ratio (trailing dividends as a share of trailing EPS;
  a company paying a dividend while losing money scores worst) and
  dividend growth over the trailing year
- Risk: beta, plus annualized volatility and maximum drawdown over the
  last 3 years (via `SQA::RiskManager`)
- Yield: trailing 12-month dividends over the current price, capped so an
  outlier yield (often a warning sign, not free money) can't dominate

Everything is read through `SQA::Stock`: prices from `stock.df`, and the
fundamentals (beta, trailing EPS, dividend payment history) from
`stock.overview`, where they were stored when the database was built. It
runs offline, and stocks that paid no dividend in the last year (AMZN,
TSLA) are listed separately rather than ranked. The fundamentals are a
snapshot, so the figures are as of the database's last price bar.

**Run it:**
```bash
bundle exec ruby examples/09_dividend_quality_screener.rb            # every stock in the database
bundle exec ruby examples/09_dividend_quality_screener.rb AAPL MSFT F # a chosen few
```

**Output:**
- Dividend metrics per stock: price, trailing dividends, yield, payout, growth, beta, max drawdown
- Ranked table: highest quality, lowest risk, highest yield first

---

### 10. Strategy Lab (`10_strategy_lab.rb`)

**Backtest a strategy and find out whether the result means anything**

`SQA::Lab` runs a full evaluation of a signal and reports a PASS / CAUTION /
FAIL verdict:

- Look-ahead test (catches a signal that peeks at the future)
- Permutation test (is the timing better than chance?)
- Parameter plateau scan (is the result robust to nearby settings?)
- Walk-forward analysis (does the edge survive out of sample?)
- Execution-cost sensitivity and market-regime breakdown

**Run it:**
```bash
bundle exec ruby examples/10_strategy_lab.rb          # synthetic prices
bundle exec ruby examples/10_strategy_lab.rb AAPL     # bars from the example database
```

**Output:**
- A Markdown report with each check and its verdict

---

### 11. WallStreetZen (`11_wall_street_zen.rb`)

**Everything `SQA::WallStreetZen` can find out about one stock**

Reads wallstreetzen.com's public pages for a ticker (no API key) and prints
each part:

- Company, Zen Rating and its component grades, scores against the industry
- Valuation: price against WallStreetZen's fair value, P/E, P/B, P/S, PEG against industry and market
- 64 days of prices with fair value; quarterly and yearly fundamentals
- The site's pass/fail checks behind the Zen Score
- Analyst consensus, every analyst rating (the newest few are locked for signed-out readers), and the track records (rank, win rate, average return, Sharpe) of the analysts behind them
- Consensus EPS and revenue forecasts, with growth against industry and market
- Ownership split, top shareholders and a year of insider trades
- Dividends, earnings, yearly revenue history, company statistics, news, industry peers, and the site-wide analyst ranking

**Run it:**
```bash
bundle exec ruby examples/11_wall_street_zen.rb NVDA
bundle exec ruby examples/11_wall_street_zen.rb BRK.B --rows 0      # every row of the long tables
bundle exec ruby examples/11_wall_street_zen.rb AAPL --analysts 10  # more track records
bundle exec ruby examples/11_wall_street_zen.rb KO --raw > ko.json  # every page's full data as JSON
bundle exec ruby examples/11_wall_street_zen.rb --help
```

About 15 requests a second apart, so a run takes 15-20 seconds. Needs network
access. WallStreetZen's fair value and Zen Rating are its own models, and
analyst ratings are opinions: not investment advice.

---

### Data source demos (12-16)

Examples 11 through 16 each show everything one of SQA's data sources can
find out about a ticker given on the command line. Each prints a usage
statement with no arguments or `-h`/`--help`, takes `--rows N` (rows in long
tables; `0` for all), runs straight from the checkout, and reports a source
that fails or refuses instead of stopping. They share `support/demo_app.rb`
(command line and formatting) and, for the price sources,
`support/price_report.rb`. They call the sources directly, so none of them
writes to `sqa.db`.

| Example | Source | Needs |
|---------|--------|-------|
| `11_wall_street_zen.rb` | `SQA::WallStreetZen` | nothing |
| `12_finviz.rb` | `SQA::Finviz` | nothing |
| `13_fmp.rb` | `SQA::FMP` (fundamentals) | `FMP_API_KEY` |
| `14_alpaca_prices.rb` | `SQA::DataFrame::Alpaca` | `APCA_API_KEY_ID`, `APCA_API_SECRET_KEY` |
| `15_fmp_prices.rb` | `SQA::DataFrame::Fmp` | `FMP_API_KEY` |
| `16_yahoo_prices.rb` | `SQA::DataFrame::YahooFinance` | nothing (rate-limited) |

#### 12. Finviz (`12_finviz.rb`)

One request to Finviz's quote page: company, sector, industry, country, size
and description; all ~84 snapshot figures grouped into valuation, income and
margins, EPS and growth, dividend, balance sheet, ownership and short
interest, performance, technicals, trading and analysts; analyst rating
changes; insider transactions with their SEC filing links; news; peers; and
the ETFs that hold the stock.

```bash
bundle exec ruby examples/12_finviz.rb AAPL
```

#### 13. Financial Modeling Prep fundamentals (`13_fmp.rb`)

The company profile, trailing-twelve-month ratios, key executives, dividend
history, the income statement, balance sheet and cash-flow statement (every
field, one column per year), the US Treasury yield curve, and the overview
Hash `SQA::Stock` stores. Spends 10 of the free plan's ~250 daily calls.

```bash
bundle exec ruby examples/13_fmp.rb AAPL
bundle exec ruby examples/13_fmp.rb KO --years 3 --quarterly   # quarters may need a paid plan
```

#### 14-16. Daily prices from Alpaca, FMP and Yahoo Finance

Each fetches the ticker's whole daily history from one source and reports it
with `support/price_report.rb`: span, latest bars, returns from a week to ten
years, 52-week and all-time ranges, volume, volatility, the largest drawdown,
the biggest daily moves, and tables by year and by month. Each adds what only
its source gives:

- `14_alpaca_prices.rb`: history from 2016 (SIP feed, split-adjusted), fetched
  with SPY (or `--benchmark SYMBOL`) in one `recent_many` batch request, for
  beta, correlation and returns side by side.
- `15_fmp_prices.rb`: about five years of bars in one call (close only, no
  dividend adjustment).
- `16_yahoo_prices.rb`: history back to the first trading day, plus what
  Yahoo's adjusted close adds: every ex-dividend date with the dividend's
  size, and the total return with dividends against the price return. Yahoo
  rate-limits hard; after HTTP 429 wait 15 minutes, or set `YF_COOKIE` and
  `YF_CRUMB`.

```bash
bundle exec ruby examples/14_alpaca_prices.rb AAPL --benchmark QQQ
bundle exec ruby examples/15_fmp_prices.rb MSFT
bundle exec ruby examples/16_yahoo_prices.rb KO --rows 0
```

### 17. Maintenance Mode (`17_maintenance_mode.rb`)

Just for fun. SQA is offline for maintenance, and says so forever: every 4
seconds a new notice gives the library a new name made from one random word
for each of S, Q and A ("Squirrels Quantifying Acorns", "Sadly Quarterly
Anxiety") and a new excuse. Ctrl-C stops it. It takes no arguments and needs
nothing: no `sqa`, no network, no API key.

Each notice is drawn as a framed card, sized to the terminal's width (24 to 64 columns) with the words wrapped to
fit. On a terminal the system's `clear` command runs before each card, which
on macOS erases the scrollback as well as the window, and the card is
centered across and down with the cursor hidden. Ctrl-C clears the last card
away too, so none is left in the terminal's history. Any earlier scrollback
is erased as well. The words stay in the terminal's own text color, in
bold; the only color is bright yellow on the frame. `NO_COLOR` drops the color; piped output gets plain cards,
one after another, with no clearing or centering.

```bash
bundle exec ruby examples/17_maintenance_mode.rb
```

### 18. Named Screens (`18_named_screens.rb`)

Runs stock screens saved by name in a screens file through
`SQA::Screener.named` and shows how each one works: its description, its SQL
condition and ordering, the columns the screener computes for it (prices and
TA-Lib indicators named in the condition), and the tickers in your market
store that match, with those columns. `all` runs every screen and ends with a
summary of matches and times. With no arguments it prints its usage.

By default it reads `examples/screens.yml`, beside the script: three screens
built on simple moving averages (golden cross, above the 200-day SMA, and a
pullback to the 50-day SMA in an uptrend). `--file` reads another screens
file, such as your own `~/.config/sqa/screens.yml`, where
`SQA::Screener.named` looks when no path is given. See the "Saved screens"
section of `docs/advanced/screener.md` for the format.

Prices come from your configured `sqa.db`, which it never writes, so it
needs no network and no API key.

```bash
bundle exec ruby examples/18_named_screens.rb --list
bundle exec ruby examples/18_named_screens.rb all
bundle exec ruby examples/18_named_screens.rb golden_cross above_200_day_sma --rows 10
bundle exec ruby examples/18_named_screens.rb pullback_to_50_day_sma --as-of 2026-12-01
bundle exec ruby examples/18_named_screens.rb all --file ~/.config/sqa/screens.yml
```

---

## Running All Examples

To run all examples in sequence (skipping 17, which never ends on its own):

```bash
for example in examples/[0-9]*.rb; do
  [[ $example == *17_maintenance_mode.rb ]] && continue
  echo "Running $example..."
  bundle exec ruby "$example"
  echo ""
done
```

## Integration Examples

### Combining Strategy Generator + Genetic Programming

```ruby
# Discover patterns from history
generator = SQA::StrategyGenerator.new(stock: stock, min_gain_percent: 10.0)
patterns = generator.discover_patterns

# Use GP to optimize the top pattern's parameters
top_pattern = patterns.first
gp = SQA::GeneticProgram.new(stock: stock)
gp.define_genes(
  rsi_period: (10..20).to_a,
  # ... based on pattern conditions
)
gp.fitness do |genes|
  # Build a strategy from genes and return its backtest score, e.g.
  # SQA::Backtest.new(stock: stock, strategy: strategy).run.total_return
end
best = gp.evolve   # => SQA::GeneticProgram::Individual (best.genes, best.fitness)
```

### Combining KBS + Stream

```ruby
# Create KBS strategy (default rules)
kbs = SQA::Strategy::KBS.new

# Add to real-time stream. Stream calls a strategy Class's .trade or any
# callable, so hand it the instance's #execute method.
stream = SQA::Stream.new(ticker: 'AAPL', strategies: [kbs.method(:execute)])
stream.on_signal { |signal, data| execute_trade(signal, data) }  # your own method

# Feed live data
stream.update(price: 150.25, volume: 1_000_000)
```

### Combining FPL + Pattern Discovery

```ruby
# Use FPL analysis to filter high-quality opportunities
generator = SQA::StrategyGenerator.new(
  stock: stock,
  min_gain_percent: 8.0,
  fpop: 10,
  max_fpl_risk: 25.0  # Filter by risk
)

patterns = generator.discover_patterns
# Only includes opportunities with FPL risk ≤ 25%
```

### Combining Pattern Context + Sector Analysis

```ruby
# Discover sector-wide patterns
analyzer = SQA::SectorAnalyzer.new
tech_stocks = ['AAPL', 'MSFT', 'GOOGL'].map { |t| SQA::Stock.new(ticker: t) }

tech_stocks.each { |stock| analyzer.add_stock(stock, sector: :technology) }

# Find patterns that work across the sector (extra keywords go to
# SQA::StrategyGenerator.new)
sector_patterns = analyzer.discover_sector_patterns(
  :technology,
  tech_stocks,
  min_gain_percent: 5.0,
  fpop: 10
)
sector_patterns.first  # => { conditions: {...}, stocks: ["aapl", "msft"], avg_frequency: ..., avg_gain: ... }

# Add context per stock: regime, seasonality, sector
generator = SQA::StrategyGenerator.new(stock: tech_stocks.first, min_gain_percent: 5.0)
patterns = generator.discover_context_aware_patterns(sector: :technology)

patterns.first.context.market_regime   # => :bull
patterns.first.context.sector          # => :technology
patterns.first.context.valid_months    # => [10, 11, 12] (empty without a seasonal pattern)
```

### Full Pipeline: Generate → Optimize → Validate → Stream

```ruby
# 1. Discover context-aware patterns
generator = SQA::StrategyGenerator.new(stock: stock, fpop: 10)
patterns = generator.discover_context_aware_patterns(
  analyze_regime: true,
  analyze_seasonal: true,
  sector: :technology
)

# 2. Walk-forward validate
validated = generator.walk_forward_validate(
  train_size: 250,
  test_size: 60,
  step_size: 30
)

# 3. Generate strategy from the best pattern (a lambda taking a vector)
discovered_strategy = generator.generate_strategy(pattern_index: 0)

# 4. Optimize with GP
gp = SQA::GeneticProgram.new(stock: stock)
# ... define_genes and fitness for the discovered strategy's parameters ...
best = gp.evolve                                 # best.genes holds the parameters
optimized_strategy = build_strategy(best.genes)  # your own builder: a Class with .trade or a callable

# 5. Deploy to real-time stream with runtime validation
stream = SQA::Stream.new(ticker: 'AAPL', strategies: [optimized_strategy])
stream.on_signal do |signal, data|
  # Check if pattern is valid for current conditions
  regime = SQA::MarketRegime.detect(stock)
  if patterns.first.context.valid_for?(
    date: Date.today,
    regime: regime[:type],
    sector: :technology
  )
    execute_trade(signal, data)
  end
end
```

## Data Requirements

None: every example reads the example database described above.

Example 6 has extra sections, and example 7 all of its sections, that run
only when `RUN_INTEGRATION_TESTS=1` is set; they also use the example database.

## Output Files

- `/tmp/sqa_discovered_patterns.csv` - patterns exported by example 2

## Next Steps

After running these examples:

1. **Customize Parameters**: Adjust thresholds, periods, and constraints
2. **Test on Multiple Stocks**: Validate patterns across different securities
3. **Walk-Forward Validation**: Test on out-of-sample data
4. **Combine Techniques**: Use strategy generator + GP + KBS together
5. **Production Deployment**: Connect to real WebSocket data feeds

## Educational Disclaimer

⚠️ **Important**: All examples are for educational purposes only. Past performance does not guarantee future results. Always paper trade and thoroughly test before risking real capital.

## Contributing

Found a bug or have an improvement? Please submit an issue or pull request!
