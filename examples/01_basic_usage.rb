#!/usr/bin/env ruby
# frozen_string_literal: true

# 01_basic_usage.rb
#
# The starting point for the SQA (Stock Qualitative Analysis) core library.
# It walks through the everyday building blocks you will reach for first:
#
#   1. Setup & configuration
#   2. Technical indicators (SMA, EMA, RSI)
#   3. Portfolio management (buy / sell / value / summary)
#   4. Working with SQA::DataFrame
#   5. Loading real market data and running a backtest
#
# Run it from the repository root:
#   bundle exec ruby examples/01_basic_usage.rb
#
# Sections 1–4 need no market data. Section 5 loads AAPL from
# examples/sqa-example.db, the small market database shipped with the
# examples, so the whole script runs offline with no API key.
#
# NOTE: SQA is an educational tool for learning technical analysis, NOT
# production trading software. Do not make real financial decisions with it.

# Load this checkout's lib/ ahead of any installed sqa gem, so the example
# runs against the code beside it however it is launched.
$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'sqa'

# ---------------------------------------------------------------------------
# Small output helpers (kept tiny so each is trivial to reason about).
# ---------------------------------------------------------------------------

def heading(title)
  puts "\n#{'=' * 68}"
  puts title
  puts '=' * 68
end

# A deterministic, oldest-first price series so the example is reproducible.
# TA-Lib (and therefore SQAI) expects arrays in oldest-first order: index 0 is
# the oldest observation, the last index is the most recent.
def sample_prices(count = 60, start: 100.0)
  (0...count).map { |i| (start + (i * 0.35) + (Math.sin(i / 4.0) * 6)).round(2) }
end

# ===========================================================================
# 1. Setup & configuration
# ===========================================================================
heading('1. Setup & configuration')

# SQA.init loads configuration (defaults < env vars < config file) and prepares
# the library. Call it once before doing anything else.
SQA.init

# Use the small market database shipped with these examples
# (examples/sqa-example.db) rather than your own ~/sqa_data/sqa.db, and treat
# it as a fixed snapshot: tickers already in it are never refreshed.
SQA.config.data_dir          = __dir__
SQA.config.database_filename = 'sqa-example.db'
SQA.config.lazy_update       = true

puts <<~SETUP
  SQA version : #{SQA::VERSION}
  Database    : #{SQA::Store.market_path}
  (Daily price bars for AAPL, AMZN, F, GOOGL, MSFT, NVDA and TSLA. A ticker
   that is not in it is fetched from FMP, then Yahoo Finance, then Alpha Vantage.)
SETUP

# ===========================================================================
# 2. Technical indicators
# ===========================================================================
heading('2. Technical indicators (SMA, EMA, RSI)')

# All indicator math lives in the sqa-tai gem and is reached through SQAI
# (a shortcut for SQA::TAI). Indicators operate on plain Ruby Arrays of
# Floats — extract a price array, then hand it to an indicator.
prices = sample_prices

begin
  sma = SQAI.sma(prices, period: 20)   # Simple Moving Average
  ema = SQAI.ema(prices, period: 20)   # Exponential Moving Average
  rsi = SQAI.rsi(prices, period: 14)   # Relative Strength Index (0–100)

  puts <<~IND
    #{prices.length} prices, latest = #{prices.last}

    SMA(20) latest : #{sma.last.round(2)}
    EMA(20) latest : #{ema.last.round(2)}
    RSI(14) latest : #{rsi.last.round(2)}   (>70 overbought, <30 oversold)
  IND
rescue StandardError => e
  # SQAI raises if the TA-Lib C library isn't installed (brew install ta-lib).
  puts "Skipping indicators — #{e.message}"
end

# ===========================================================================
# 3. Portfolio management
# ===========================================================================
heading('3. Portfolio management')

# SQA::Portfolio tracks cash, positions, and trade history with P&L. It needs
# no market data — it just records the trades you make.
portfolio = SQA::Portfolio.new(initial_cash: 10_000.0, commission: 1.0)

portfolio.buy('AAPL', shares: 10, price: 150.0)
portfolio.sell('AAPL', shares: 4, price: 165.0)   # take some profit

# Pass the latest prices to value/summary so unrealized P&L can be computed.
current_prices = { 'AAPL' => 170.0 }
summary = portfolio.summary(current_prices)

puts <<~PORT
  Bought 10 AAPL @ $150, sold 4 @ $165, now marked at $170.

  Cash on hand   : $#{summary[:current_cash]}
  Open positions : #{summary[:positions_count]}
  Total value    : $#{summary[:total_value]}
  Profit / loss  : $#{summary[:profit_loss]} (#{summary[:profit_loss_percent]}%)
  Trades         : #{summary[:total_trades]} (#{summary[:buy_trades]} buy, #{summary[:sell_trades]} sell)
PORT

# ===========================================================================
# 4. Working with SQA::DataFrame
# ===========================================================================
heading('4. Working with SQA::DataFrame')

# SQA::DataFrame wraps a pure-Ruby columnar table. You will usually
# get one from a Stock, but you can also build one directly — here from an
# array of hashes. Prefer column operations over row iteration.
df = SQA::DataFrame.from_aofh(
  [
    { timestamp: '2024-01-02', adj_close_price: 100.0, volume: 1_000 },
    { timestamp: '2024-01-03', adj_close_price: 102.5, volume: 1_400 },
    { timestamp: '2024-01-04', adj_close_price: 101.0, volume: 1_100 },
    { timestamp: '2024-01-05', adj_close_price: 104.0, volume: 1_800 }
  ]
)

# df.data is the underlying SQA::DataFrame::Table; column access returns a series
# you can turn into a Ruby Array with .to_a.
puts <<~DF
  Rows    : #{df.size}
  Columns : #{df.data.columns.join(', ')}
  Closes  : #{df['adj_close_price'].to_a.inspect}
DF

# ===========================================================================
# 5. Real market data + a backtest
# ===========================================================================
heading('5. Real market data + a backtest')

begin
  # Reads AAPL's daily bars from the example database.
  stock = SQA::Stock.new(ticker: 'AAPL')
  closes = stock.df['adj_close_price'].to_a
  dates  = stock.df['timestamp'].to_a

  puts <<~STOCK
    Loaded #{stock.ticker.upcase}: #{stock.df.data.height} rows, #{dates.first} to #{dates.last}
    columns: #{stock.df.data.columns.join(', ')}
    price range: $#{closes.min.round(2)} – $#{closes.max.round(2)}
  STOCK

  # A strategy is anything Backtest can call for a signal. The simplest form is
  # a lambda: it receives the price history up to "today" and returns one of
  # :buy, :sell, or :hold. (You can also write a class with a `trade(vector)`
  # method — see the other examples in this directory.)
  #
  # This one is a moving-average crossover: hold the stock while its 5-day
  # average is above its 20-day average (the short-term trend is up), and
  # get out when it falls below.
  crossover_strategy = lambda do |history|
    next :hold if history.length < 20

    fast = SQAI.sma(history, period: 5).last
    slow = SQAI.sma(history, period: 20).last
    fast > slow ? :buy : :sell
  end

  # With no start_date / end_date, Backtest runs over every bar the stock has.
  results = SQA::Backtest.new(
    stock: stock,
    strategy: crossover_strategy,
    initial_capital: 10_000.0,
    commission: 1.0
  ).run

  puts "\n#{results.summary}"
rescue StandardError => e
  puts <<~MISS
    Could not run this section (#{e.class}: #{e.message}).

    It reads AAPL from #{SQA::Store.market_path},
    the example database that ships with this repository. Check that the
    file is present.
  MISS
end

heading('Done')
puts 'Next: explore 02_strategy_generator.rb, 03_genetic_programming.rb, and the others.'
