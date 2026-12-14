# Strategy Lab

## Overview

`SQA::Lab` is a research workflow built to make a backtest hard to fool yourself with.
A plain backtest answers "what would this rule have made?". The Lab also asks the
questions that decide whether that number means anything:

| Question | Stage |
| --- | --- |
| Does the signal secretly use future data? | `Lookahead` |
| Did the timing beat chance, or just ride the market? | `Mcpt` (permutation test) |
| Is this parameter a broad plateau or a lucky spike? | `ParamScan` |
| Would re-optimising have worked on data it had not seen? | `WalkForward` |
| Does it survive a late fill or a higher cost? | `Sensitivity` |
| Did all the profit come from one year or one regime? | `Regimes` |

![SQA::Lab pipeline](../assets/images/strategy-lab-pipeline.svg)

The design is adapted from the ideas in
[Blave Agent](https://github.com/Blave-TW/blave-agent) (Apache-2.0); the Ruby
implementation is original to SQA.

!!! warning "Educational use only"
    A backtest describes the past. Passing every gate is not a forecast and not
    investment advice. Trading can lose all of your money.

## Quick Start

```ruby
require 'sqa'

bars   = SQA::Lab::Bars.from_stock(SQA::Stock.new(ticker: 'AAPL'))
signal = ->(b, fast, slow) { SQA::Lab::Signals.sma_cross(b, fast: fast, slow: slow) }

evaluation = SQA::Lab.evaluate(
  bars,
  signal:  signal,
  current: [20, 60],                                        # the parameters under test
  rows:    { name: 'fast', lo: 5,  hi: 50,  integer: true },
  cols:    { name: 'slow', lo: 20, hi: 200, integer: true },
  valid:   ->(fast, slow) { fast < slow },
  name:    'SMA cross', symbol: 'AAPL'
)

puts evaluation.verdict       # => :pass, :caution or :fail
puts evaluation.to_markdown   # the full report
evaluation.to_h               # headline numbers for JSON
```

The scan and walk-forward need several years of bars, far more than the
slowest window (200 here); with too little history walk-forward is skipped and
flagged. `examples/10_strategy_lab.rb` runs this evaluation offline on
synthetic bars. `fee:`, `warmup:`, `mcpt_n:` and `seed:` are optional.

## The model

### Signals are target positions

A signal function takes bars and returns **one target weight per bar**:
`1.0` fully long, `0.0` flat, `-1.0` fully short, `nil` "keep the previous weight".

Two rules, both enforced by how the engine works rather than by convention:

- **Causal.** The weight for bar *t* may use bars `0..t` only.
- **Unshifted.** Do not lag the output yourself. A weight decided on bar *t*'s close is
  filled at bar *t+1*'s **open**; the engine applies that lag.

```ruby
SQA::Lab::Signals.sma_cross(bars, fast: 20, slow: 60)
SQA::Lab::Signals.rsi_reversion(bars, entry: 30, exit: 55)
SQA::Lab::Signals.breakout(bars, entry: 55, exit: 20)
SQA::Lab::Signals.hysteresis(values, enter: 70, exit: 50)        # two-threshold latch
SQA::Lab::Signals.from_strategy(SQA::Strategy::RSI, bars)        # adapt a classic strategy
```

### Costs are never zero by default

Every change in weight pays a per-side cost (`|Δweight| × fee`). The default is
`SQA::Lab::Costs::DEFAULT_FEES[:us_stock]` = 0.10% per side, meant to cover commission,
spread and slippage together. Passing `fee: 0` is allowed and flagged in the report.

### The engine

```ruby
result = SQA::Lab::Backtest.run(bars, positions, fee: 0.001, warmup: 60)

result.stats         # Sharpe, Sortino, Omega, max drawdown, annual and total return
result.benchmark     # the same statistics for buy-and-hold
result.trades        # round trips with entry/exit dates and P&L
result.trade_stats   # win rate, profit factor, exposure, turnover
result.warnings      # zero fee, never traded, leverage
```

This engine is separate from the share-based `SQA::Backtest`, which fills on the
signal bar's close. Use the Lab engine when the result has to be defensible.

## Validation stages

### Look-ahead test

```ruby
check = SQA::Lab::Lookahead.check(bars, signal: ->(b) { my_signal.call(b) })
check.verdict   # => :pass, :leak or :skip
```

The signal is re-run on several truncated copies of the history. A causal signal
cannot change an earlier value when later bars are removed, so any reproduced
difference is a leak. A non-deterministic signal yields `:skip`, which is reported as
"not verified" and never as a pass.

### Permutation test

```ruby
mcpt = SQA::Lab::Mcpt.run(closes: bars.closes, positions: positions, fee: 0.001)
mcpt.p_value        # fraction of shuffled histories that did at least as well
mcpt.significant?   # p < 0.05
```

Returns are shuffled while the position series stays fixed, so turnover and cost are
identical in every permutation. Shuffling the positions instead would multiply the
trade count and make any strategy look significant.

### Parameter scan

```ruby
rows = SQA::Lab::ParamScan.nice_grid(5, 50, current: 20, integer: true)
cols = SQA::Lab::ParamScan.nice_grid(20, 200, current: 60, integer: true)
scan = SQA::Lab::ParamScan.run(bars, rows, cols, signal: signal, fee: 0.001, warmup: 200)

scan.best_row, scan.best_col   # the plateau pick
scan.plateau_sharpe            # mean Sharpe of its 3x3 neighbourhood
scan.peak_robustness           # how much of the best single cell survives nearby
```

Cells are ranked by the mean Sharpe of their neighbourhood, so an isolated spike
loses to a broad plateau. If the plateau lands on the border of the grid the axis is
extended once and rescanned. A combination that never trades is left empty, not
scored as 0, since a do-nothing 0 would beat every losing cell.

### Walk-forward

```ruby
wf = SQA::Lab::WalkForward.run(bars, rows, cols, signal: signal, fee: 0.001, warmup: 200)

wf.oos_stats   # statistics of the stitched out-of-sample series
wf.wfe         # walk-forward efficiency: out-of-sample Sharpe / in-sample Sharpe
wf.runs        # one row per re-optimisation
```

Parameters are re-picked in each training window and applied to the window that
follows. Walk-forward answers "would re-optimising have worked?". It does **not**
hand you parameters to adopt; use the scan plateau for that.

### Execution sensitivity

```ruby
grid = SQA::Lab::Sensitivity.run(result.bars, result.positions, fee: 0.001)
grid.delays[1].sharpe   # the same trades filled one bar late
grid.breakeven_fee      # per-side cost at which the gross profit is gone
```

### Protective exits

```ruby
exits = SQA::Lab::Exits.apply(positions, bars, stop_pct: 0.05, trail_pct: 0.10, max_bars: 60)
exits.positions   # feed these to Backtest.run
exits.exits       # which bar, which rule
```

An exit is decided on a close and filled at the next open, never at the stop price.
After an exit the position stays flat until the base signal changes side.

## Quality gates

`evaluation.checks` returns one `Check` per gate and `evaluation.verdict` is the worst
of them. Thresholds live in `SQA::Lab::Quality` as named constants.

| Gate | Fails or warns when |
| --- | --- |
| Look-ahead | a leak is reproduced (**fail**); not verifiable (warn) |
| Costs | the fee is 0 |
| Trades | none (**fail**); fewer than 30 |
| Benchmark | Sharpe does not beat buy-and-hold |
| Permutation test | p ≥ 0.05 |
| Plateau | isolated peak, plateau on a border, or current parameters are not the pick |
| Walk-forward | efficiency below 0.5, or out-of-sample Sharpe not positive |
| Delay | a one-bar delay keeps under half the Sharpe |
| Fee headroom | breakeven cost under twice the assumed cost |

A gate reports. The decision stays with you.

## Allocating across strategies

```ruby
returns = { 'trend' => trend_daily_returns, 'reversion' => reversion_daily_returns }
result  = SQA::Lab::Allocator.walk_forward(returns, dates, allocator: :inverse_vol, lookback: 90)

result.stats                     # out-of-sample performance of the weighting method
result.random.beats_sharpe_pct   # share of random static portfolios it beat
result.turnover_per_year         # what the method costs to follow
```

Built-ins are `:equal` (the default: a fitted method must earn its turnover),
`:inverse_vol` and `:sharpe_weighted`. A custom allocator is any callable taking
`(returns, lookback)` and returning `{ name => weight }`.

## Paper trading

```ruby
account = SQA::Lab::Paper::Account.new(File.expand_path('~/sqa_data/paper'), initial_cash: 100_000)

account.order('AAPL', 10, price: 187.20, client_order_id: 'run-42-aapl')   # safe to retry
account.rebalance({ 'AAPL' => 0.5, 'MSFT' => 0.3 }, prices)
account.equity(prices)

account.guard.trip(reason: 'drawdown limit', source: 'monitor')   # anyone may stop
account.guard.clear(confirmed_by: 'Dewayne')                      # only a named human resumes
account.audit.entries                                             # every attempt, filled or not
```

Nothing here talks to a broker; fills are simulated at the price you supply. The
account is long-only and unlevered.

## See also

- [Backtesting](backtesting.md) for the share-based `SQA::Backtest`
- [Risk Management](risk-management.md)
- [Portfolio Optimizer](portfolio-optimizer.md)
