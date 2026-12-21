#!/usr/bin/env ruby
# frozen_string_literal: true

# 14_alpaca_prices.rb
#
# SQA::DataFrame::Alpaca: daily bars from Alpaca's Market Data API (SQA's
# default price source), and everything they show about one stock.
#
#   1. Fetch the ticker's full daily history and SPY's in ONE request, with
#      Alpaca.recent_many (it batches up to 100 tickers a request)
#   2. Report the history: span, latest bars, returns, ranges, volume,
#      volatility, drawdown, biggest moves, yearly and monthly tables
#   3. Compare the stock with SPY: beta, correlation, returns side by side
#
# Run it from the repository root (or directly: it is executable):
#   bundle exec ruby examples/14_alpaca_prices.rb TICKER [options]
#
# Needs a free Alpaca account's keys: APCA_API_KEY_ID and APCA_API_SECRET_KEY.
# The free plan's bars come from the SIP feed back to 2016, split-adjusted
# (not dividend-adjusted), and stop 16 minutes ago. Calls the adapter directly,
# so nothing is written to sqa.db.
#
# NOTE: SQA is an educational tool, NOT production trading software. Past
# prices describe the past.

require_relative 'support/price_report'

# Reports a ticker's Alpaca daily bars and its comparison with a benchmark.
class AlpacaDemo < DemoApp
  SOURCE = 'Alpaca'
  USAGE  = <<~USAGE
    Usage: 14_alpaca_prices.rb TICKER [options]

    Shows everything SQA::DataFrame::Alpaca's daily bars tell about one stock:
    history span, latest bars, returns over 1 week to 10 years, 52-week and
    all-time ranges, volume, volatility, the largest drawdown, the biggest daily
    moves, a table by year and by month, and beta, correlation and returns
    against a benchmark (SPY), fetched in the same batch request.

    Options:
      -b, --benchmark SYMBOL  ticker to compare with (default SPY)
      -n, --rows N            rows to show in long tables (default 10; 0 = all)
      -h, --help              show this help

    Examples:
      bundle exec ruby examples/14_alpaca_prices.rb AAPL
      bundle exec ruby examples/14_alpaca_prices.rb BRK.B --benchmark QQQ --rows 0

    Requires APCA_API_KEY_ID and APCA_API_SECRET_KEY (a free Alpaca account).
    An educational tool: none of this is investment advice.
  USAGE

  def self.defaults = { benchmark: 'SPY' }

  def self.add_options(opts, options)
    opts.on('-b', '--benchmark SYMBOL') { options[:benchmark] = it.upcase }
  end

  private

  def report
    benchmark = @options[:benchmark]
    frames    = SQA::DataFrame::Alpaca.recent_many([@ticker, benchmark].uniq, full: true)
    report    = PriceReport.print(frames[@ticker] || frames[@ticker.tr('.', '-')],
                                  "#{@ticker}: daily bars from Alpaca (SIP feed, split-adjusted, not dividend-adjusted)",
                                  rows: @rows)
    other = frames[benchmark]
    report.compare(PriceReport.new(other, rows: @rows), benchmark) if other && benchmark != @ticker
    disclaimer
  end
end

exit(AlpacaDemo.run(ARGV)) if $PROGRAM_NAME == __FILE__
