#!/usr/bin/env ruby
# frozen_string_literal: true

# Example: Using Genetic Programming to Evolve Trading Strategy Parameters
#
# This example shows how to use SQA::GeneticProgram to automatically
# find optimal parameters for a trading strategy through evolution.

# Load this checkout's lib/ ahead of any installed sqa gem, so the example
# runs against the code beside it however it is launched.
$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))
require 'sqa'

SQA.init

# Use the small market database shipped with these examples
# (examples/sqa-example.db) rather than your own ~/sqa_data/sqa.db, and treat
# it as a fixed snapshot: tickers already in it are never refreshed.
SQA.config.data_dir          = __dir__
SQA.config.database_filename = 'sqa-example.db'
SQA.config.lazy_update       = true

puts "=" * 60
puts "Genetic Programming Strategy Evolution"
puts "=" * 60
puts

# Load stock data
puts "Loading stock data for AAPL..."
stock = SQA::Stock.new(ticker: 'AAPL')
puts "Loaded #{stock.df.data.height} days of price history"
puts

# Evaluate every candidate over this recent window (not the full multi-decade
# history) so the genetic search finishes in seconds rather than minutes.
BACKTEST_START = '2024-01-01'

# Define a simple RSI-based strategy factory
def create_rsi_strategy(period:, buy_threshold:, sell_threshold:)
  Class.new do
    define_singleton_method(:trade) do |vector|
      prices = vector.respond_to?(:prices) ? vector.prices : nil
      return :hold unless prices && prices.size > period

      # RSI only needs a recent window, not the full history. Slicing keeps the
      # backtest fast when trade() is called once per simulated day (otherwise
      # each call re-runs RSI over the entire growing price series — O(n^2)).
      current_rsi = SQAI.rsi(prices.last(period * 3), period: period).last
      return :hold if current_rsi.nil? # not enough data yet (warmup)

      # Use evolved thresholds
      if    current_rsi < buy_threshold  then :buy
      elsif current_rsi > sell_threshold then :sell
      else  :hold
      end
    rescue StandardError => e
      puts "  Strategy error: #{e.message}"
      :hold
    end
  end
end

# Create genetic program
gp = SQA::GeneticProgram.new(
  stock: stock,
  population_size: 10,     # Small population for a fast demo
  generations: 5,          # Few generations for a fast demo
  mutation_rate: 0.15,
  crossover_rate: 0.7
)

# Define gene constraints (parameter space to explore)
puts "Defining gene constraints..."
gp.define_genes(
  period: (7..30).to_a,           # RSI period: 7-30 days
  buy_threshold: (20..40).to_a,   # Buy when RSI below this
  sell_threshold: (60..80).to_a   # Sell when RSI above this
)
puts "  RSI Period: 7-30"
puts "  Buy Threshold: 20-40"
puts "  Sell Threshold: 60-80"
puts

# Define fitness function (how to evaluate a strategy)
puts "Defining fitness function (backtest total return)..."
gp.fitness do |genes|
  # Create strategy with these genes
  strategy = create_rsi_strategy(
    period: genes[:period],
    buy_threshold: genes[:buy_threshold],
    sell_threshold: genes[:sell_threshold]
  )

  # Backtest the strategy. We evaluate over a recent window (not the full
  # multi-decade history) so the fitness function stays fast — it runs once per
  # individual, every generation.
  backtest = SQA::Backtest.new(
    stock: stock,
    strategy: strategy,
    initial_capital: 10_000.0,
    commission: 1.0,
    start_date: BACKTEST_START
  )

  results = backtest.run
  results.total_return # Higher return = higher fitness
rescue => e
  puts "  Backtest failed for #{genes}: #{e.message}"
  -100.0 # Poor fitness for failed backtests
end
puts

# Run evolution
puts "Starting evolution..."
puts "-" * 60
best = gp.evolve
puts "-" * 60
puts

# Display results
puts "Evolution Results:"
puts "=" * 60
puts "Best Parameters Found:"
puts "  RSI Period: #{best.genes[:period]}"
puts "  Buy Threshold: #{best.genes[:buy_threshold]}"
puts "  Sell Threshold: #{best.genes[:sell_threshold]}"
puts "  Fitness (Total Return): #{(best.fitness * 100).round(2)}%"
puts

# Show evolution history
puts "Evolution History:"
puts "-" * 60
gp.history.each do |gen|
  puts "Generation #{gen[:generation]}: " \
       "Best=#{(gen[:best_fitness] * 100).round(2)}%, Avg=#{(gen[:avg_fitness] * 100).round(2)}%"
end
puts

# Test the best strategy
puts "Testing Best Strategy:"
puts "-" * 60
best_strategy = create_rsi_strategy(
  period: best.genes[:period],
  buy_threshold: best.genes[:buy_threshold],
  sell_threshold: best.genes[:sell_threshold]
)

backtest = SQA::Backtest.new(
  stock: stock,
  strategy: best_strategy,
  initial_capital: 10_000.0,
  commission: 1.0,
  start_date: BACKTEST_START
)

results = backtest.run

puts "Backtest Results:"
puts "  Total Return: #{(results.total_return * 100).round(2)}%"
puts "  Sharpe Ratio: #{results.sharpe_ratio.round(2)}"
puts "  Max Drawdown: #{(results.max_drawdown * 100).round(2)}%"
puts "  Win Rate: #{(results.win_rate * 100).round(2)}%"
puts "  Total Trades: #{results.total_trades}"
puts

puts "Example complete!"
