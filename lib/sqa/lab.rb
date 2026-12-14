# lib/sqa/lab.rb
# frozen_string_literal: true

# SQA::Lab -- the strategy laboratory.
#
# A weight-based ("target position") research workflow whose whole purpose is
# to make a backtest hard to fool yourself with:
#
#   * signals decided on a bar's close are filled at the NEXT bar's open
#   * every position change pays a per-side cost; a cost of zero is flagged
#   * a Monte Carlo permutation test says whether the timing beat chance
#   * a parameter scan picks a plateau, never an isolated peak
#   * walk-forward re-picks the parameters and reports out-of-sample results
#   * quality gates turn all of that into a plain verdict
#
# The design is adapted from the ideas in Blave Agent
# (https://github.com/Blave-TW/blave-agent, Apache-2.0); the implementation
# is original Ruby. Educational use only -- a backtest describes the past.
#
# @example Evaluate an SMA crossover
#   # Needs several years of bars: far more than the slowest window (200).
#   bars   = SQA::Lab::Bars.from_stock(SQA::Stock.new(ticker: 'AAPL'))
#   signal = ->(b, fast, slow) { SQA::Lab::Signals.sma_cross(b, fast: fast, slow: slow) }
#   report = SQA::Lab.evaluate(bars, signal: signal, current: [20, 60],
#                              rows: { name: 'fast', lo: 5, hi: 50, integer: true },
#                              cols: { name: 'slow', lo: 20, hi: 200, integer: true },
#                              valid: ->(fast, slow) { fast < slow })
#   puts report.to_markdown
module SQA
  module Lab
    # Raised when Lab inputs are unusable (mismatched lengths, no data, ...).
    class Error < StandardError; end
  end
end

require_relative 'lab/bars'
require_relative 'lab/costs'
require_relative 'lab/stats'
require_relative 'lab/pnl'
require_relative 'lab/trades'
require_relative 'lab/backtest'
require_relative 'lab/mcpt'
require_relative 'lab/param_scan'
require_relative 'lab/walk_forward'
require_relative 'lab/benchmark'
require_relative 'lab/regimes'
require_relative 'lab/exits'
require_relative 'lab/signals'
require_relative 'lab/lookahead'
require_relative 'lab/sensitivity'
require_relative 'lab/quality'
require_relative 'lab/report'
require_relative 'lab/evaluation'
require_relative 'lab/allocator'
require_relative 'lab/paper'
