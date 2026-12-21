#!/usr/bin/env ruby
# frozen_string_literal: true

# 16_yahoo_prices.rb
#
# SQA::DataFrame::YahooFinance: daily bars from Yahoo Finance's chart API (no
# key; SQA's second fallback price source), and everything they show about
# one stock.
#
#   1. Fetch the ticker's whole daily history, back to its first trading day
#   2. Report it: span, latest bars, returns, ranges, volume, volatility,
#      drawdown, biggest moves, yearly and monthly tables
#   3. Show what Yahoo's adjusted close adds: the dividends and splits folded
#      into it, and the total return with dividends against the price return
#
# Run it from the repository root (or directly: it is executable):
#   bundle exec ruby examples/16_yahoo_prices.rb TICKER [options]
#
# No key. Yahoo's chart API is undocumented and rate-limits hard: after an
# HTTP 429 SQA makes no Yahoo request for 15 minutes. YF_COOKIE and YF_CRUMB
# skip the cookie handshake. Calls the adapter directly, so nothing is written
# to sqa.db.
#
# NOTE: SQA is an educational tool, NOT production trading software. Past
# prices describe the past.

require_relative 'support/price_report'

# Reports a ticker's Yahoo Finance daily bars, adjusted close included.
class YahooPricesDemo < DemoApp
  SOURCE = 'Yahoo Finance'
  USAGE  = <<~USAGE
    Usage: 16_yahoo_prices.rb TICKER [options]

    Shows everything SQA::DataFrame::YahooFinance's daily bars tell about one
    stock: its whole history back to the first trading day, latest bars,
    returns over 1 week to 10 years, 52-week and all-time ranges, volume,
    volatility, the largest drawdown, the biggest daily moves, tables by year
    and by month, and what the adjusted close adds: the dividends and splits
    it folds in, and the total return with dividends.

    Options:
      -n, --rows N   rows to show in long tables (default 10; 0 = all)
      -h, --help     show this help

    Examples:
      bundle exec ruby examples/16_yahoo_prices.rb KO
      bundle exec ruby examples/16_yahoo_prices.rb AAPL --rows 0

    No API key. Yahoo rate-limits: after HTTP 429, wait 15 minutes (or set
    YF_COOKIE and YF_CRUMB). An educational tool: none of this is investment advice.
  USAGE

  private

  def report
    frame = SQA::DataFrame::YahooFinance.recent(@ticker, full: true)
    PriceReport.print(frame, "#{@ticker}: daily bars from Yahoo Finance, with Yahoo's adjusted close", rows: @rows)
    adjustments(frame)
    disclaimer
  end

  # Yahoo's close is already split-adjusted; its adjusted close also divides
  # out every later dividend. So the ratio adj/close steps up on each
  # ex-dividend date, by about that dividend as a share of the price.
  def adjustments(frame)
    heading('What the adjusted close adds (dividends)')
    dates  = frame['timestamp'].to_a.map { day(it) }
    closes = frame['close_price'].to_a.map(&:to_f)
    adj    = frame['adj_close_price'].to_a.map(&:to_f)
    events = adj.zip(closes).map { |a, c| a / c }.each_cons(2).with_index.filter_map do |(before, after), i|
      step = (after / before) - 1
      [dates[i + 1], step, closes[i] * step] if step.abs > 0.0002
    end
    pairs([['Ex-dividend dates found', events.size],
           ['Price return, whole history', pct((closes.last / closes.first) - 1)],
           ['Total return with dividends', pct((adj.last / adj.first) - 1)]])
    rows = events.reverse.map { |date, step, amount| [date, pct(step), money(amount)] }
    table(['Ex-date', 'Share of price', 'About (per share)'], limit(rows))
  end
end

exit(YahooPricesDemo.run(ARGV)) if $PROGRAM_NAME == __FILE__
