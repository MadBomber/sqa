# 📚 API Reference

Complete API documentation for all SQA classes and modules.

!!! tip "Auto-Generated Documentation"
    This documentation is automatically generated from YARD comments in the source code.
    Last updated: 2026-12-13 21:29:15

## 🎯 SQA

### [📦 **Backtest**](sqa_backtest.md)

### [📦 **BadParameterError**](sqa_badparametererror.md)

!!! abstract ""
    Raised when a method parameter is invalid.

### [📦 **Config**](sqa_config.md)

!!! abstract ""
    Configuration class for SQA settings.

### [📦 **ConfigurationError**](sqa_configurationerror.md)

!!! abstract ""
    Raised when SQA configuration is invalid or missing.

### [📦 **DataFetchError**](sqa_datafetcherror.md)

!!! abstract ""
    Raised when unable to fetch data from a data source (API, file, etc.).

### [📦 **DataFrame**](sqa_dataframe.md)

!!! abstract ""
    Shared .recent(ticker, full:, from_date:) template for daily-price sources

### [📦 **Ensemble**](sqa_ensemble.md)

!!! abstract ""
    Ensemble - Combine multiple trading strategies

### [📦 **FMP**](sqa_fmp.md)

### [🔧 **FPOP**](sqa_fpop.md)

### [📦 **GeneticProgram**](sqa_geneticprogram.md)

### [🔧 **Lab**](sqa_lab.md)

### [🔧 **MarketCalendar**](sqa_marketcalendar.md)

!!! abstract ""
    When a new daily bar can exist.

### [🔧 **MarketRegime**](sqa_marketregime.md)

### [📦 **MultiTimeframe**](sqa_multitimeframe.md)

!!! abstract ""
    MultiTimeframe - Analyze patterns across multiple timeframes

### [📦 **PatternMatcher**](sqa_patternmatcher.md)

!!! abstract ""
    PatternMatcher - Find similar historical patterns

### [📦 **PluginManager**](sqa_pluginmanager.md)

### [📦 **Portfolio**](sqa_portfolio.md)

### [📦 **PortfolioOptimizer**](sqa_portfoliooptimizer.md)

!!! abstract ""
    PortfolioOptimizer - Multi-objective portfolio optimization

### [📦 **RiskManager**](sqa_riskmanager.md)

!!! abstract ""
    RiskManager - Comprehensive risk management and position sizing

### [🔧 **SeasonalAnalyzer**](sqa_seasonalanalyzer.md)

### [📦 **SectorAnalyzer**](sqa_sectoranalyzer.md)

### [📦 **Stock**](sqa_stock.md)

!!! abstract ""
    Represents a stock with price history, metadata, and technical analysis capabilities.

### [🔧 **Store**](sqa_store.md)

!!! abstract ""
    SQLite-backed persistence for SQA, split across two database files.

### [📦 **Strategy**](sqa_strategy.md)

!!! abstract ""
    This module needs to be extend'ed within

### [📦 **StrategyGenerator**](sqa_strategygenerator.md)

### [📦 **Stream**](sqa_stream.md)

### [📦 **Ticker**](sqa_ticker.md)

!!! abstract ""
    sqa/lib/sqa/ticker.rb


## 📦 SQA::GeneticProgram

### [📦 **Individual**](sqa_geneticprogram_individual.md)

!!! abstract ""
    Represents an individual trading strategy with specific parameters

### [📦 **Settings**](sqa_geneticprogram_settings.md)

!!! abstract ""
    Evolution hyperparameters, exposed through the accessors delegated below.


## 📦 SQA::Lab

### [🔧 **Allocator**](sqa_lab_allocator.md)

!!! abstract ""
    Capital allocation ACROSS strategies (or assets), and an honest test of it.

### [📦 **Axis**](sqa_lab_axis.md)

!!! abstract ""
    One scan axis: a parameter name and its values.

### [🔧 **Backtest**](sqa_lab_backtest.md)

!!! abstract ""
    A weight-based backtest: target positions in, statistics and trades out.

### [📦 **Bars**](sqa_lab_bars.md)

!!! abstract ""
    Daily OHLCV bars, oldest first, as plain parallel arrays.

### [🔧 **Benchmark**](sqa_lab_benchmark.md)

!!! abstract ""
    What a strategy has to beat.

### [🔧 **Costs**](sqa_lab_costs.md)

!!! abstract ""
    Default per-side trading cost. A backtest that trades for free is the

### [📦 **Error**](sqa_lab_error.md)

!!! abstract ""
    Raised when Lab inputs are unusable (mismatched lengths, no data, ...).

### [📦 **Evaluation**](sqa_lab_evaluation.md)

!!! abstract ""
    Everything the Lab learned about one strategy on one instrument.

### [📦 **EvaluationRequest**](sqa_lab_evaluationrequest.md)

!!! abstract ""
    The arguments of Lab.evaluate. See there for each field.

### [🔧 **Exits**](sqa_lab_exits.md)

!!! abstract ""
    Applies protective exits to a base position series.

### [🔧 **Lookahead**](sqa_lab_lookahead.md)

!!! abstract ""
    Truncation-invariance test for look-ahead bias.

### [🔧 **Mcpt**](sqa_lab_mcpt.md)

!!! abstract ""
    Monte Carlo Permutation Test for strategy edge.

### [🔧 **Paper**](sqa_lab_paper.md)

!!! abstract ""
    Paper trading with the safety rails a real desk would want. Nothing here

### [🔧 **ParamScan**](sqa_lab_paramscan.md)

!!! abstract ""
    Two-dimensional parameter scan that picks a PLATEAU, not a peak.

### [🔧 **Pnl**](sqa_lab_pnl.md)

!!! abstract ""
    Prices a target-position series with no lookahead.

### [🔧 **Quality**](sqa_lab_quality.md)

!!! abstract ""
    Quality gates: turns an evaluation's raw numbers into checks and a verdict.

### [🔧 **Regimes**](sqa_lab_regimes.md)

!!! abstract ""
    Splits a strategy's returns by market condition, to show WHERE the

### [🔧 **Report**](sqa_lab_report.md)

!!! abstract ""
    Renders an Evaluation as Markdown.

### [📦 **ScanSetup**](sqa_lab_scansetup.md)

!!! abstract ""
    The settings every scan cell is priced with: the signal, the per-side

### [🔧 **Sensitivity**](sqa_lab_sensitivity.md)

!!! abstract ""
    Execution-sensitivity grid: how fragile is the result to the two things a

### [🔧 **Signals**](sqa_lab_signals.md)

!!! abstract ""
    Signal builders: bars in, one target weight per bar out.

### [🔧 **Stats**](sqa_lab_stats.md)

!!! abstract ""
    Annualized performance statistics from a per-bar return series.

### [🔧 **Trades**](sqa_lab_trades.md)

!!! abstract ""
    Turns a priced position series into round-trip trades and trade statistics.

### [🔧 **WalkForward**](sqa_lab_walkforward.md)

!!! abstract ""
    Rolling walk-forward validation: re-pick the parameters in every training


## 📦 Top Level

### [📦 **AlphaVantageAPI**](alphavantageapi.md)

!!! abstract ""
    Alpha Vantage API wrapper

### [📦 **ApiError**](apierror.md)

!!! abstract ""
    Raised when an external API returns an error response.

### [📦 **NotImplemented**](notimplemented.md)

!!! abstract ""
    Raised when a feature is not yet implemented.

### [📦 **RateLimitError**](ratelimiterror.md)

!!! abstract ""
    Raised when a data source refuses requests for being sent too many

### [🔧 **SQA**](sqa.md)

!!! abstract ""
    Knowledge-Based Strategy using RETE Forward Chaining

### [📦 **String**](string.md)

!!! abstract ""
    File:  string.rb


## 📦 SQA::Stream

### [📦 **Bar**](sqa_stream_bar.md)

!!! abstract ""
    One market-data update as handed to #update.

### [📦 **Series**](sqa_stream_series.md)

!!! abstract ""
    A point-in-time copy of the price buffers that computes indicators.

### [📦 **Status**](sqa_stream_status.md)

!!! abstract ""
    Latest emitted signal and number of updates received.

### [🔧 **Support**](sqa_stream_support.md)

!!! abstract ""
    Stateless helpers: strategy execution, vote counting, price range.


## 📦 SQA::Lab::Pnl

### [📦 **Result**](sqa_lab_pnl_result.md)


## 📦 SQA::Backtest

### [🔧 **Metrics**](sqa_backtest_metrics.md)

!!! abstract ""
    Performance and trade statistics, as plain functions of their inputs.

### [🔧 **Parts**](sqa_backtest_parts.md)

!!! abstract ""
    Value objects one run is built from.

### [📦 **Results**](sqa_backtest_results.md)

!!! abstract ""
    Represents the results of a backtest


## 📦 SQA::Backtest::Parts

### [📦 **Quote**](sqa_backtest_parts_quote.md)

!!! abstract ""
    One bar's price for the traded ticker.

### [📦 **Sizing**](sqa_backtest_parts_sizing.md)

!!! abstract ""
    How much cash each buy commits: all of it (:all_cash) or a fraction,

### [📦 **Tape**](sqa_backtest_parts_tape.md)

!!! abstract ""
    The price series one run walks over, oldest first.


## 📦 SQA::Lab::Mcpt

### [📦 **Result**](sqa_lab_mcpt_result.md)

### [📦 **Scorer**](sqa_lab_mcpt_scorer.md)

!!! abstract ""
    Scores one return ordering against the fixed positions and costs.

### [📦 **Settings**](sqa_lab_mcpt_settings.md)

!!! abstract ""
    How many permutations, from which seed, annualized how.


## 📦 SQA::Lab::Exits

### [🔧 **CloseTrigger**](sqa_lab_exits_closetrigger.md)

!!! abstract ""
    Levels tested against the close: worst and best price are both the close.

### [📦 **Exit**](sqa_lab_exits_exit.md)

### [🔧 **IntrabarTrigger**](sqa_lab_exits_intrabartrigger.md)

!!! abstract ""
    Levels tested against the bar's range.

### [📦 **Result**](sqa_lab_exits_result.md)

### [📦 **Rules**](sqa_lab_exits_rules.md)

### [📦 **Trade**](sqa_lab_exits_trade.md)

!!! abstract ""
    An open trade: mutable on purpose, it lives for one pass over the bars.

### [📦 **Walk**](sqa_lab_exits_walk.md)

!!! abstract ""
    The state of one pass over the bars: mutable on purpose, like Trade.


## 📦 SQA::Lab::Paper

### [📦 **Account**](sqa_lab_paper_account.md)

!!! abstract ""
    A simulated brokerage account: cash plus average-cost positions,

### [📦 **Audit**](sqa_lab_paper_audit.md)

!!! abstract ""
    Append-only audit log: one JSON object per line, flushed to disk.

### [📦 **Guard**](sqa_lab_paper_guard.md)

!!! abstract ""
    Global kill switch. The HALT file's existence is what counts; its JSON

### [📦 **Halted**](sqa_lab_paper_halted.md)

!!! abstract ""
    Raised when the guard blocks an order. Nothing was booked.

### [📦 **Rejected**](sqa_lab_paper_rejected.md)

!!! abstract ""
    Raised when an order would spend money the account does not have.

### [📦 **Ticket**](sqa_lab_paper_ticket.md)

!!! abstract ""
    One order as booked: positive quantity buys, negative sells.


## 📦 SQA::Lab::Paper::Account

### [📦 **Fill**](sqa_lab_paper_account_fill.md)


## 📦 SQA::Lab::Stats

### [📦 **Summary**](sqa_lab_stats_summary.md)


## 📦 SQA::Portfolio

### [📦 **Position**](sqa_portfolio_position.md)

!!! abstract ""
    Represents a single position in the portfolio

### [📦 **Trade**](sqa_portfolio_trade.md)

!!! abstract ""
    Represents a single trade


## 📦 SQA::Lab::Trades

### [📦 **OpenTrade**](sqa_lab_trades_opentrade.md)

!!! abstract ""
    A trade being built during one pass: mutable on purpose.

### [📦 **Step**](sqa_lab_trades_step.md)

!!! abstract ""
    One bar of a priced position series: the weight held after its fill

### [📦 **Summary**](sqa_lab_trades_summary.md)

### [📦 **Trade**](sqa_lab_trades_trade.md)


## 📦 SQA::Store

### [📦 **Base**](sqa_store_base.md)

!!! abstract ""
    Shared connection handling and schema migration for SQA's SQLite stores.

### [📦 **Importer**](sqa_store_importer.md)

!!! abstract ""
    One-time migration of a legacy `data_dir` into the SQLite stores.

### [📦 **Market**](sqa_store_market.md)

!!! abstract ""
    Persistent store for market data: stock metadata, daily price history,

### [📦 **Portfolio**](sqa_store_portfolio.md)

!!! abstract ""
    Persistent store for portfolios, their trades, positions, and valuation

### [📦 **StockDocuments**](sqa_store_stockdocuments.md)

!!! abstract ""
    The JSON document columns of a stocks row, in column order. Both are


## 📦 SQA::Lab::Quality

### [📦 **Check**](sqa_lab_quality_check.md)


## 📦 SQA::Lab::Regimes

### [📦 **Bucket**](sqa_lab_regimes_bucket.md)


## 📊 SQA::Strategy

### [📦 **BollingerBands**](sqa_strategy_bollingerbands.md)

### [🔧 **Common**](sqa_strategy_common.md)

### [📦 **Consensus**](sqa_strategy_consensus.md)

### [📦 **EMA**](sqa_strategy_ema.md)

### [📦 **KBS**](sqa_strategy_kbs.md)

### [📦 **MACD**](sqa_strategy_macd.md)

### [📦 **MP**](sqa_strategy_mp.md)

### [📦 **MR**](sqa_strategy_mr.md)

### [📦 **RSI**](sqa_strategy_rsi.md)

### [📦 **Random**](sqa_strategy_random.md)

### [📦 **SMA**](sqa_strategy_sma.md)

### [📦 **Stochastic**](sqa_strategy_stochastic.md)

### [📦 **VolumeBreakout**](sqa_strategy_volumebreakout.md)

!!! abstract ""
    Volume Breakout strategy


## 📦 SQA::Lab::Backtest

### [📦 **Result**](sqa_lab_backtest_result.md)


## 📦 SQA::Lab::Allocator

### [📦 **Result**](sqa_lab_allocator_result.md)

### [📦 **WalkSettings**](sqa_lab_allocator_walksettings.md)

!!! abstract ""
    The knobs of .walk_forward.


## 📦 SQA::Lab::Benchmark

### [📦 **RandomRequest**](sqa_lab_benchmark_randomrequest.md)

!!! abstract ""
    What .random_portfolios compares against, and how it draws.

### [📦 **RandomResult**](sqa_lab_benchmark_randomresult.md)


## 📦 SQA::Lab::Lookahead

### [📦 **Result**](sqa_lab_lookahead_result.md)


## 📦 SQA::DataFrame

### [📦 **AlphaVantage**](sqa_dataframe_alphavantage.md)

### [🔧 **DailyPriceSource**](sqa_dataframe_dailypricesource.md)

### [📦 **Data**](sqa_dataframe_data.md)

!!! abstract ""
    Data class to store stock metadata

### [📦 **FetchWindow**](sqa_dataframe_fetchwindow.md)

!!! abstract ""
    The window a price source's .recent is asked for: the keywords every

### [📦 **Fmp**](sqa_dataframe_fmp.md)

### [📦 **Series**](sqa_dataframe_series.md)

!!! abstract ""
    One named column of a {Table}: an immutable, ordered list of values.

### [📦 **Stooq**](sqa_dataframe_stooq.md)

### [📦 **Table**](sqa_dataframe_table.md)

!!! abstract ""
    The columnar table behind {SQA::DataFrame}: named, equal-length columns of

### [📦 **YahooFinance**](sqa_dataframe_yahoofinance.md)


## 📦 SQA::Lab::ParamScan

### [📦 **AxisKind**](sqa_lab_paramscan_axiskind.md)

!!! abstract ""
    Whether an axis holds integers or reals.

### [📦 **GridOptions**](sqa_lab_paramscan_gridoptions.md)

!!! abstract ""
    The shape of one axis built by .nice_grid.

### [🔧 **HighEdge**](sqa_lab_paramscan_highedge.md)

### [🔧 **IntegerScale**](sqa_lab_paramscan_integerscale.md)

!!! abstract ""
    An integer axis (bar counts, periods): whole steps of at least 1, and

### [🔧 **LowEdge**](sqa_lab_paramscan_lowedge.md)

!!! abstract ""
    The two ends of an axis, for .extend_axis.

### [🔧 **RealScale**](sqa_lab_paramscan_realscale.md)

!!! abstract ""
    A real-valued axis: any {1, 2, 2.5, 5} x 10^k step, values kept as Floats.

### [📦 **Result**](sqa_lab_paramscan_result.md)


## 📦 SQA::Store::Importer

### [🔧 **Legacy**](sqa_store_importer_legacy.md)

!!! abstract ""
    Pure readers for the legacy file formats: no store access, no state.

### [📦 **Report**](sqa_store_importer_report.md)

!!! abstract ""
    What the run did. Every collection holds ticker symbols or filenames,

### [📦 **Tally**](sqa_store_importer_tally.md)

!!! abstract ""
    Report state gathered during one run; `run` starts a fresh one.


## 📦 SQA::Lab::Sensitivity

### [📦 **Cell**](sqa_lab_sensitivity_cell.md)

### [📦 **Result**](sqa_lab_sensitivity_result.md)


## 📦 SQA::PatternMatcher

### [🔧 **ChartPatterns**](sqa_patternmatcher_chartpatterns.md)

!!! abstract ""
    Chart-pattern recognition over a price series and its extrema

### [🔧 **PatternMath**](sqa_patternmatcher_patternmath.md)

!!! abstract ""
    Pure numeric helpers: distances, correlation and summary statistics

### [📦 **SearchSpec**](sqa_patternmatcher_searchspec.md)

!!! abstract ""
    What a similarity search compares and how: window length, distance


## 📦 SQA::SectorAnalyzer

### [🔧 **Builders**](sqa_sectoranalyzer_builders.md)

!!! abstract ""
    Builders for the rules and fact attribute hashes of sector blackboards.

### [📦 **FactQuery**](sqa_sectoranalyzer_factquery.md)

!!! abstract ""
    A blackboard query: facts of one type whose attributes include every


## 📦 SQA::Store::Portfolio

### [📦 **CopyMode**](sqa_store_portfolio_copymode.md)

!!! abstract ""
    How {#copy_portfolio} carries history into a target kind; see there.

### [🔧 **CostBasis**](sqa_store_portfolio_costbasis.md)

!!! abstract ""
    Cost-basis arithmetic, extended onto Portfolio as its class methods.

### [🔧 **Editing**](sqa_store_portfolio_editing.md)

!!! abstract ""
    Updating a portfolio's editable attributes.

### [📦 **Fill**](sqa_store_portfolio_fill.md)

!!! abstract ""
    The part of a trade that the position arithmetic depends on.

### [📦 **Holding**](sqa_store_portfolio_holding.md)

!!! abstract ""
    A position as it is written — the shape the cost-basis arithmetic

### [📦 **KindChange**](sqa_store_portfolio_kindchange.md)

!!! abstract ""
    Turning a portfolio with buy/sell history into a watchlist.

### [📦 **NewPortfolio**](sqa_store_portfolio_newportfolio.md)

!!! abstract ""
    The keywords {#create_portfolio} takes.

### [🔧 **Rows**](sqa_store_portfolio_rows.md)

!!! abstract ""
    Pure conversions between stored rows, {SQA::Portfolio} objects and

### [🔧 **Rules**](sqa_store_portfolio_rules.md)

!!! abstract ""
    Pure validation messages: nil when the value is acceptable.

### [📦 **TradeRequest**](sqa_store_portfolio_traderequest.md)

!!! abstract ""
    The keywords {#record_trade} takes besides portfolio_id:, normalized:

### [🔧 **Transfer**](sqa_store_portfolio_transfer.md)

!!! abstract ""
    Copying, saving and loading {SQA::Portfolio} objects, import, export


## 📦 SQA::Store::Portfolio::Transfer

### [📦 **SaveOptions**](sqa_store_portfolio_transfer_saveoptions.md)

!!! abstract ""
    The keywords {#save_portfolio} takes besides as:.


## 📦 SQA::Lab::WalkForward

### [📦 **Result**](sqa_lab_walkforward_result.md)

### [📦 **Run**](sqa_lab_walkforward_run.md)

### [📦 **Schedule**](sqa_lab_walkforward_schedule.md)

!!! abstract ""
    Training-window length and re-pick interval, in calendar days.

### [📦 **Search**](sqa_lab_walkforward_search.md)

!!! abstract ""
    What every run of a walk-forward pass shares: the bars, the grid, the

### [📦 **Stitched**](sqa_lab_walkforward_stitched.md)

!!! abstract ""
    The priced out-of-sample series and where it starts on the full bars.


## 📦 AlphaVantageAPI

### [📦 **Endpoint**](alphavantageapi_endpoint.md)

!!! abstract ""
    One Alpha Vantage function: its API name, required keywords and optional


## 📊 SQA::StrategyGenerator

### [📦 **ContextAnalysis**](sqa_strategygenerator_contextanalysis.md)

!!! abstract ""
    Detects market regime and seasonality for a stock and tags patterns

### [🔧 **IndicatorCache**](sqa_strategygenerator_indicatorcache.md)

!!! abstract ""
    Pre-calculates every indicator series used for state extraction

### [🔧 **IndicatorStates**](sqa_strategygenerator_indicatorstates.md)

!!! abstract ""
    Classifies indicator values into discrete states. TA-Lib pads the

### [🔧 **InflectionPoints**](sqa_strategygenerator_inflectionpoints.md)

!!! abstract ""
    Local minima and maxima of a price series

### [📦 **Pattern**](sqa_strategygenerator_pattern.md)

!!! abstract ""
    Represents a discovered indicator pattern

### [📦 **PatternContext**](sqa_strategygenerator_patterncontext.md)

!!! abstract ""
    Pattern Context - metadata about when/where pattern is valid

### [🔧 **PatternMiner**](sqa_strategygenerator_patternminer.md)

!!! abstract ""
    Mines single-, two- and three-indicator patterns from profitable points

### [📦 **ProfitScanner**](sqa_strategygenerator_profitscanner.md)

!!! abstract ""
    Scans inflection points, applies the FPL filters and collects a

### [📦 **ProfitablePoint**](sqa_strategygenerator_profitablepoint.md)

!!! abstract ""
    Represents a profitable trade opportunity discovered in historical data

### [📦 **Settings**](sqa_strategygenerator_settings.md)

!!! abstract ""
    Discovery settings: the gain/loss thresholds that decide whether an

### [📦 **StrategyBuilder**](sqa_strategygenerator_strategybuilder.md)

!!! abstract ""
    Builds executable strategies (Proc, Class or KBS) from a pattern

### [📦 **WalkForward**](sqa_strategygenerator_walkforward.md)

!!! abstract ""
    Walk-forward validation: discover on a rolling training window, then


## 📊 SQA::StrategyGenerator::WalkForward

### [📦 **Plan**](sqa_strategygenerator_walkforward_plan.md)

!!! abstract ""
    Window sizes and the step between consecutive windows, in days

### [📦 **Window**](sqa_strategygenerator_walkforward_window.md)

!!! abstract ""
    Train/test index boundaries (end exclusive) for one iteration


## 📦 SQA::Stock

### [🔧 **ClassMethods**](sqa_stock_classmethods.md)

!!! abstract ""
    Class-level API: the shared Faraday connection, source validation and

### [🔧 **Conversions**](sqa_stock_conversions.md)

!!! abstract ""
    Pure conversions of API payloads and arguments used by SQA::Stock.

### [🔧 **PriceRefresh**](sqa_stock_pricerefresh.md)

!!! abstract ""
    Decides whether new bars should be requested for this stock, and fetches


## 📦 SQA::RiskManager

### [🔧 **Stats**](sqa_riskmanager_stats.md)

!!! abstract ""
    Pure statistics behind the risk metrics.


## 📦 SQA::MultiTimeframe

### [🔧 **Analysis**](sqa_multitimeframe_analysis.md)

!!! abstract ""
    Pure price-series analysis behind the timeframe comparisons.


## 📦 SQA::DataFrame::Table

### [🔧 **Construction**](sqa_dataframe_table_construction.md)

!!! abstract ""
    Builds a table's columns from CSV text, a Hash of columns or an Array


## 📦 SQA::PortfolioOptimizer

### [🔧 **Calc**](sqa_portfoliooptimizer_calc.md)

!!! abstract ""
    Pure portfolio arithmetic behind the optimizers.


## 📊 SQA::Strategy::KBS

### [🔧 **FactClassifier**](sqa_strategy_kbs_factclassifier.md)

!!! abstract ""
    Classifies raw indicator values into the symbolic levels the KBS rules


