#!/usr/bin/env ruby
# frozen_string_literal: true

# 09_dividend_quality_screener.rb
#
# Screens stocks for dividend QUALITY (is the dividend affordable and
# growing?), RISK (beta, volatility, drawdown) and YIELD, then ranks the
# dividend payers by a weighted composite score: highest quality, lowest
# risk, highest yield first.
#
# Everything comes from examples/sqa-example.db through SQA::Stock:
#
#   * stock.df       -- daily price bars (volatility, drawdown, current price)
#   * stock.overview -- company fundamentals stored with the stock: beta,
#                       trailing EPS and the dividend payment history
#
# So the screener runs offline and needs no API key. The fundamentals are a
# snapshot taken from Financial Modeling Prep when the database was built,
# and every figure below is measured as of the last price bar.
#
# Run it from the repository root:
#   bundle exec ruby examples/09_dividend_quality_screener.rb            # every stock in the database
#   bundle exec ruby examples/09_dividend_quality_screener.rb AAPL MSFT F
#
# NOTE: SQA is an educational tool for learning technical analysis, NOT
# production trading software. Do not make real financial decisions with it.

# Load this checkout's lib/ ahead of any installed sqa gem, so the example
# runs against the code beside it however it is launched.
$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'sqa'
require 'date'

# ---------------------------------------------------------------------------
# Settings
# ---------------------------------------------------------------------------

TRADING_DAYS_PER_YEAR = 252
RISK_LOOKBACK_YEARS   = 3   # window for volatility and drawdown

# Scoring bounds: (low, high) thresholds mapped to a 0-100 score. These are
# fixed judgment calls, not relative to the other stocks, so a 40% payout
# ratio scores the same whether it is screened alongside two tickers or
# twenty.
PAYOUT_RATIO_BOUNDS    = [0.30, 1.20].freeze  # lower is better
DIVIDEND_GROWTH_BOUNDS = [-0.10, 0.20].freeze # higher is better
BETA_BOUNDS            = [0.3, 2.0].freeze    # lower is better
VOLATILITY_BOUNDS      = [0.15, 0.65].freeze  # lower is better (annualized)
DRAWDOWN_BOUNDS        = [0.10, 0.70].freeze  # lower (abs value) is better
YIELD_BOUNDS           = [0.0, 0.12].freeze   # higher is better, capped at 12%

QUALITY_WEIGHT = 0.40
RISK_WEIGHT    = 0.35
YIELD_WEIGHT   = 0.25

# ---------------------------------------------------------------------------
# Scoring primitives -- pure functions, easy to test in isolation
# ---------------------------------------------------------------------------

# Maps value to a 0-100 score where higher raw values score higher.
# low maps to 0, high maps to 100, everything outside is clamped.
def scale_higher_is_better(value, low, high)
  return nil if value.nil?

  pct = (value - low) / (high - low).to_f
  (pct.clamp(0.0, 1.0) * 100).round(1)
end

# Maps value to a 0-100 score where lower raw values score higher.
# low maps to 100, high maps to 0, everything outside is clamped.
def scale_lower_is_better(value, low, high)
  return nil if value.nil?

  pct = (high - value) / (high - low).to_f
  (pct.clamp(0.0, 1.0) * 100).round(1)
end

# @param scores [Array<Float, nil>]
# @return [Float, nil] mean of the non-nil scores
def average(scores)
  present = scores.compact
  return nil if present.empty?

  (present.sum / present.size.to_f).round(1)
end

# @param prices [Array<Float>] oldest-first closing prices
# @return [Array<Float>] simple daily returns
def daily_returns(prices) = prices.each_cons(2).map { |a, b| (b - a) / a }

# @param returns [Array<Float>] daily returns
# @return [Float, nil] annualized standard deviation of the returns
def annualized_volatility(returns)
  return nil if returns.size < 2

  mean = returns.sum / returns.size.to_f
  variance = returns.sum { |r| (r - mean)**2 } / returns.size.to_f
  Math.sqrt(variance) * Math.sqrt(TRADING_DAYS_PER_YEAR)
end

# ---------------------------------------------------------------------------
# Dividend arithmetic -- pure functions over the stored payment history
# ---------------------------------------------------------------------------

# @param dividends [Array<Hash>] oldest-first payments with "date" (ISO) and "dividend"
# @param as_of [Date]
# @return [Array<Float>] amounts paid in the 365 days up to and including +as_of+
def trailing_payments(dividends, as_of)
  window = (as_of - 364)..as_of
  dividends.select { |payment| window.cover?(Date.parse(payment['date'])) }.map { |payment| payment['dividend'].to_f }
end

# Change in the per-payment amount across the trailing year: the latest
# payment against the first one in the same 12 months.
#
# @param payments [Array<Float>] oldest-first amounts, from #trailing_payments
# @return [Float, nil] fractional growth, or nil with fewer than two payments
def dividend_growth(payments)
  return nil if payments.size < 2 || !payments.first.positive?

  (payments.last / payments.first) - 1.0
end

# @param annual_dividend [Float]
# @param eps [Float, nil] trailing earnings per share
# @return [Float, nil] share of earnings paid out, or nil when earnings are
#   missing or negative (a payout ratio means nothing then)
def payout_ratio(annual_dividend, eps)
  return nil if eps.nil? || !eps.positive?

  annual_dividend / eps
end

# ---------------------------------------------------------------------------
# Gather one stock's metrics from the database
# ---------------------------------------------------------------------------

# @param stock [SQA::Stock]
# @return [Hash] the raw metrics, or a :status explaining why it can't be scored
def stock_metrics(stock)
  overview = stock.overview || {}
  record = { ticker: stock.ticker.upcase, name: stock.name || overview['name'] }
  return record.merge(status: :no_fundamentals) unless overview.key?('dividends')

  dates  = stock.df['timestamp'].to_a
  prices = stock.df['adj_close_price'].to_a
  as_of  = Date.parse(dates.last)
  payments = trailing_payments(overview['dividends'], as_of)
  annual   = payments.sum
  return record.merge(status: :no_dividend) unless annual.positive?

  window = prices.last((RISK_LOOKBACK_YEARS * TRADING_DAYS_PER_YEAR) + 1)
  eps    = overview['eps']

  record.merge(
    status:          :ok,
    as_of:           as_of,
    price:           prices.last,
    annual_dividend: annual,
    dividend_yield:  annual / prices.last,
    payout_ratio:    payout_ratio(annual, eps),
    losing_money:    !eps.nil? && !eps.positive?,
    dividend_growth: dividend_growth(payments),
    beta:            overview['beta'],
    volatility:      annualized_volatility(daily_returns(window)),
    max_drawdown:    SQA::RiskManager.max_drawdown(window)[:max_drawdown]
  )
end

# ---------------------------------------------------------------------------
# Score a metrics record
# ---------------------------------------------------------------------------

# A company paying a dividend while losing money gets the worst payout score.
#
# @param record [Hash]
# @return [Float, nil]
def payout_score(record)
  return 0.0 if record[:losing_money]

  scale_lower_is_better(record[:payout_ratio], *PAYOUT_RATIO_BOUNDS)
end

# @param record [Hash] from #stock_metrics with status :ok
# @return [Hash] the record with quality, risk, yield and composite scores
def score_record(record)
  quality = average([payout_score(record),
                     scale_higher_is_better(record[:dividend_growth], *DIVIDEND_GROWTH_BOUNDS)])
  risk = average([scale_lower_is_better(record[:beta], *BETA_BOUNDS),
                  scale_lower_is_better(record[:volatility], *VOLATILITY_BOUNDS),
                  scale_lower_is_better(record[:max_drawdown]&.abs, *DRAWDOWN_BOUNDS)]) # higher = safer
  yield_score = scale_higher_is_better(record[:dividend_yield], *YIELD_BOUNDS)

  composite = if quality && risk && yield_score
                ((quality * QUALITY_WEIGHT) + (risk * RISK_WEIGHT) + (yield_score * YIELD_WEIGHT)).round(1)
              end

  record.merge(quality_score: quality, risk_score: risk, yield_score: yield_score, composite_score: composite)
end

# ---------------------------------------------------------------------------
# Output
# ---------------------------------------------------------------------------

def heading(title)
  puts <<~HEADING

    #{'=' * 78}
    #{title}
    #{'=' * 78}
  HEADING
end

def fmt_pct(value) = value.nil? ? 'N/A' : "#{(value * 100).round(1)}%"

def fmt_num(value) = value.nil? ? 'N/A' : format('%.2f', value)

def print_metrics_table(records)
  printf("%-6s %9s %9s %9s %9s %7s %8s %8s\n",
         'Ticker', 'Price', 'Div/yr', 'Yield', 'Payout', 'Growth', 'Beta', 'MaxDD')
  puts '-' * 72
  records.each do |r|
    payout = r[:losing_money] ? 'loss' : fmt_pct(r[:payout_ratio])
    printf("%-6s %9s %9s %9s %9s %7s %8s %8s\n",
           r[:ticker], fmt_num(r[:price]), fmt_num(r[:annual_dividend]), fmt_pct(r[:dividend_yield]),
           payout, fmt_pct(r[:dividend_growth]), fmt_num(r[:beta]), fmt_pct(r[:max_drawdown]))
  end
end

def print_ranked_table(ranked)
  printf("%-4s %-6s %10s %10s %10s %12s\n", 'Rank', 'Ticker', 'Quality', 'Risk', 'Yield', 'Composite')
  puts '-' * 58
  ranked.each_with_index do |r, i|
    printf("%-4d %-6s %10s %10s %10s %12s\n", i + 1, r[:ticker],
           fmt_num(r[:quality_score]), fmt_num(r[:risk_score]),
           fmt_num(r[:yield_score]), fmt_num(r[:composite_score]))
  end
end

# @param records [Array<Hash>] unscorable records
# @param status [Symbol]
# @param reason [String]
def print_excluded(records, status, reason)
  tickers = records.select { |r| r[:status] == status }.map { |r| r[:ticker] }
  puts "  #{reason}: #{tickers.join(', ')}" unless tickers.empty?
end

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

SQA.init

# Use the small market database shipped with these examples
# (examples/sqa-example.db) rather than your own ~/sqa_data/sqa.db, and treat
# it as a fixed snapshot: tickers already in it are never refreshed.
SQA.config.data_dir          = __dir__
SQA.config.database_filename = 'sqa-example.db'
SQA.config.lazy_update       = true

tickers = ARGV.empty? ? SQA::Store.market.stock_tickers : ARGV
records = tickers.map { |ticker| stock_metrics(SQA::Stock.new(ticker: ticker)) }
scored, excluded = records.partition { |r| r[:status] == :ok }
scored.map! { |r| score_record(r) }

heading('Dividend Quality & Risk Screener')
puts <<~INTRO
  Stocks : #{records.map { |r| r[:ticker] }.join(', ')}
  Data   : #{SQA::Store.market_path} (prices + stored fundamentals)
  Scoring: quality #{(QUALITY_WEIGHT * 100).to_i}% + risk #{(RISK_WEIGHT * 100).to_i}% + yield #{(YIELD_WEIGHT * 100).to_i}%
           (a higher risk score means LOWER risk)
INTRO

if scored.empty?
  puts "\nNone of these stocks has a dividend to screen."
else
  heading("Dividend metrics (as of #{scored.map { |r| r[:as_of] }.max})")
  print_metrics_table(scored)
  puts <<~NOTES

    Div/yr : dividends paid in the trailing 12 months
    Payout : Div/yr as a share of trailing EPS ("loss" = negative earnings)
    Growth : latest payment vs. the first one in the same 12 months
    MaxDD  : deepest peak-to-trough fall over the last #{RISK_LOOKBACK_YEARS} years
  NOTES

  heading('Ranked: highest quality, lowest risk, highest yield first')
  print_ranked_table(scored.sort_by { |r| -(r[:composite_score] || -Float::INFINITY) })
end

unless excluded.empty?
  heading('Not ranked')
  print_excluded(excluded, :no_dividend, 'Paid no dividend in the last 12 months')
  print_excluded(excluded, :no_fundamentals, 'No fundamentals stored in the database')
end

puts <<~DISCLAIMER

  Fundamentals are a snapshot stored in the database, not live data.
  Educational use only -- not investment advice.
DISCLAIMER
