#!/usr/bin/env ruby
# frozen_string_literal: true

# 10_strategy_lab.rb
#
# SQA::Lab: backtest a strategy AND find out whether the result means anything.
#
#   1. Build bars and a signal function
#   2. Run the full evaluation (look-ahead test, permutation test, parameter
#      plateau, walk-forward, execution sensitivity, regimes)
#   3. Print the Markdown report and its PASS / CAUTION / FAIL verdict
#   4. Show how a signal that peeks at the future is caught
#
# Run it from the repository root:
#   bundle exec ruby examples/10_strategy_lab.rb [TICKER]
#
# With a TICKER the bars come from SQA::Stock, read from examples/sqa-example.db
# (AAPL, AMZN, F, GOOGL, MSFT, NVDA, TSLA; any other ticker is fetched).
# Without one the example runs fully offline on a synthetic price series, so
# the mechanics can be seen without an API key.
#
# NOTE: SQA is an educational tool for learning technical analysis, NOT
# production trading software. A backtest describes the past.

# Load this checkout's lib/ ahead of any installed sqa gem, so the example
# runs against the code beside it however it is launched.
$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'sqa'

# A random walk with a slowly drifting trend: enough structure for a trend
# follower to find something, none of it worth trading.
def synthetic_bars(count = 1800, seed: 7)
  rng   = Random.new(seed)
  price = 100.0
  trend = 0.0
  day   = Date.new(2018, 1, 2)
  rows  = []
  while rows.size < count
    unless day.saturday? || day.sunday?
      trend = (0.97 * trend) + (0.0006 * (rng.rand - 0.5))
      open  = price * (1 + (0.004 * (rng.rand - 0.5)))
      price = open * (1 + trend + (0.02 * (rng.rand - 0.5)))
      rows << [day, open, [open, price].max * 1.004, [open, price].min * 0.996, price]
    end
    day += 1
  end
  dates, opens, highs, lows, closes = rows.transpose
  SQA::Lab::Bars.build(dates: dates, opens: opens, highs: highs, lows: lows, closes: closes)
end

ticker = ARGV.first&.upcase
bars   = if ticker
           SQA.init
           # Read bars from the example database shipped alongside this script.
           SQA.config.data_dir          = __dir__
           SQA.config.database_filename = 'sqa-example.db'
           SQA.config.lazy_update       = true
           SQA::Lab::Bars.from_stock(SQA::Stock.new(ticker: ticker))
         else
           synthetic_bars
         end

# A signal function is (bars, parameter, parameter) -> one target weight per bar.
sma_cross = ->(history, fast, slow) { SQA::Lab::Signals.sma_cross(history, fast: fast, slow: slow) }

evaluation = SQA::Lab.evaluate(
  bars,
  signal: sma_cross,
  current: [20, 60],
  rows: { name: 'fast', lo: 5, hi: 50, integer: true },
  cols: { name: 'slow', lo: 20, hi: 200, integer: true },
  valid: ->(fast, slow) { fast < slow },
  name: 'SMA cross',
  symbol: ticker || 'SYNTHETIC'
)

puts evaluation.to_markdown

# The same engine catches a signal that reads tomorrow's close.
peeking = lambda do |history, _fast, _slow|
  closes = history.closes
  closes.each_index.map { |i| closes[i + 1] && closes[i + 1] > closes[i] ? 1.0 : 0.0 }
end
cheat = SQA::Lab::Lookahead.check(bars, signal: ->(history) { peeking.call(history, 0, 0) })

puts <<~SUMMARY

  ---
  Verdict for the SMA cross: #{evaluation.verdict}
  A signal that peeks at the next close: #{cheat.verdict} (first differing bar: #{cheat.leak_date})
SUMMARY
