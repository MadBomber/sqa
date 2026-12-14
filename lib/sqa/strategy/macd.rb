# lib/sqa/strategy/macd.rb
# frozen_string_literal: true

# MACD (Moving Average Convergence Divergence) crossover strategy
# Buy when MACD line crosses above signal line (bullish)
# Sell when MACD line crosses below signal line (bearish)
#
require_relative 'common'

class SQA::Strategy::MACD
  extend SQA::Strategy::Common

  def self.trade(vector)
    prices = prices_with_at_least(vector, 35)
    return :hold unless prices

    # Calculate MACD using SQAI (returns macd, signal, histogram)
    macd_line, signal_line, = SQAI.macd(prices, fast_period: 12, slow_period: 26, signal_period: 9)
    return :hold if macd_line.nil? || signal_line.nil? || macd_line.size < 2

    crossover_signal(macd_line, signal_line)
  rescue => e
    warn "MACD strategy error: #{e.message}"
    :hold
  end

  # :buy when the MACD line crosses above the signal line over the last two
  # bars, :sell when it crosses below, :hold otherwise.
  def self.crossover_signal(macd_line, signal_line)
    prev_macd, current_macd     = macd_line.last(2)
    prev_signal, current_signal = signal_line.last(2)

    if prev_macd <= prev_signal && current_macd > current_signal
      :buy
    elsif prev_macd >= prev_signal && current_macd < current_signal
      :sell
    else
      :hold
    end
  end
  private_class_method :crossover_signal
end
