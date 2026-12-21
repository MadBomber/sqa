#!/usr/bin/env ruby
# frozen_string_literal: true

# 15_fmp_prices.rb
#
# SQA::DataFrame::Fmp: daily bars from Financial Modeling Prep (SQA's first
# fallback price source), and everything they show about one stock.
#
#   1. Fetch the ticker's full daily history (about five years) in one call
#   2. Report it: span, latest bars, returns, ranges, volume, volatility,
#      drawdown, biggest moves, yearly and monthly tables
#
# Run it from the repository root (or directly: it is executable):
#   bundle exec ruby examples/15_fmp_prices.rb TICKER [options]
#
# Needs FMP_API_KEY (free plan: about 250 calls a day, US listings; it refuses
# some symbols with HTTP 402). FMP's free bars have no adjusted close, so
# returns here leave out dividends. Calls the adapter directly, so nothing is
# written to sqa.db.
#
# NOTE: SQA is an educational tool, NOT production trading software. Past
# prices describe the past.

require_relative 'support/price_report'

# Reports a ticker's FMP daily bars.
class FmpPricesDemo < DemoApp
  SOURCE = 'FMP'
  USAGE  = <<~USAGE
    Usage: 15_fmp_prices.rb TICKER [options]

    Shows everything SQA::DataFrame::Fmp's daily bars tell about one stock:
    history span (about five years), latest bars, returns over 1 week to 5
    years, 52-week and all-time ranges, volume, volatility, the largest
    drawdown, the biggest daily moves, and a table by year and by month.

    Options:
      -n, --rows N   rows to show in long tables (default 10; 0 = all)
      -h, --help     show this help

    Examples:
      bundle exec ruby examples/15_fmp_prices.rb AAPL
      bundle exec ruby examples/15_fmp_prices.rb MSFT --rows 0

    Requires FMP_API_KEY (free plan: ~250 calls a day). One call a run.
    An educational tool: none of this is investment advice.
  USAGE

  private

  def report
    PriceReport.print(SQA::DataFrame::Fmp.recent(@ticker, full: true),
                      "#{@ticker}: daily bars from Financial Modeling Prep (close only; no dividend adjustment)",
                      rows: @rows)
    disclaimer
  end
end

exit(FmpPricesDemo.run(ARGV)) if $PROGRAM_NAME == __FILE__
