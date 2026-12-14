# Advanced Features

Explore SQA's advanced capabilities for professional-grade analysis.

## Power Tools for Serious Analysis

SQA goes beyond basic technical analysis with powerful features for portfolio management, strategy optimization, and real-time trading.

## Available Features

### Portfolio Management
Track positions, calculate P&L, manage commissions, and monitor portfolio performance.

**Key Capabilities:**
- Position tracking with share quantities
- Commission and fee calculations
- Unrealized P&L per position and overall P&L
- Persistence in the SQLite portfolio database

[Learn more →](portfolio.md)

### Backtesting Framework
Simulate trading strategies on historical data with comprehensive performance metrics.

**Performance Metrics:**
- Total return and annualized return
- Sharpe ratio
- Maximum drawdown
- Win rate and profit factor

[Learn more →](backtesting.md)

### Strategy Generator
Reverse-engineer profitable trades to discover patterns and generate new strategies.

**Workflow:**
1. Identify profitable entry/exit points
2. Capture indicator states at those points
3. Mine patterns from indicator combinations
4. Generate executable strategies

[Learn more →](strategy-generator.md)

### Genetic Programming
Evolve optimal strategy parameters using genetic algorithms.

**Process:**
- Define parameter space (genes)
- Create random population
- Evaluate fitness via backtesting
- Evolve through selection, crossover, mutation

[Learn more →](../genetic_programming.md)

### Real-Time Streaming
Process live price data with event callbacks and parallel strategy execution.

**Features:**
- Rolling window of recent data
- On-the-fly indicator calculations
- Consensus vote across multiple strategies
- Customizable callbacks

[Learn more →](streaming.md)

### FPOP Analysis
Future Period of Performance analysis for risk/reward calculations.

**Capabilities:**
- Calculate future min/max returns
- Direction classification
- Risk/reward metrics
- Quality filtering

[Learn more →](fpop.md)

### Strategy Lab
Validate a strategy with next-open fills, costs, a permutation test, a
parameter-plateau scan, walk-forward and quality gates.

[Learn more →](strategy-lab.md)

### More Tools

- [Risk Management](risk-management.md) - VaR, CVaR, position sizing, Sharpe/Sortino/Calmar, Monte Carlo
- [Portfolio Optimizer](portfolio-optimizer.md) - Maximum Sharpe, minimum variance, risk parity, rebalancing
- [Ensemble Strategies](ensemble.md) - Combine strategies by voting
- [Multi-Timeframe Analysis](multi-timeframe.md) - Daily, weekly and monthly trend alignment
- [Pattern Matcher](pattern-matcher.md) - Similar-pattern search, forecasts and chart patterns

## Example Workflow

![Advanced Workflow](../assets/images/advanced-workflow.svg)

## Use Cases

### Quantitative Research
- Pattern discovery in historical data
- Parameter optimization
- Strategy validation

### Algorithmic Trading (Educational)
- Real-time signal generation
- Portfolio tracking
- Performance monitoring

### Risk Management
- Drawdown analysis
- Volatility tracking
- Position sizing

---

**Remember**: These are powerful tools for education and research. Always test thoroughly before considering any real trading applications.
