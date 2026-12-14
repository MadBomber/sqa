# lib/sqa/strategy/stochastic.rb
# frozen_string_literal: true

# Stochastic Oscillator crossover strategy
# Buy when %K crosses above %D in oversold territory (< 20)
# Sell when %K crosses below %D in overbought territory (> 80)
#
require_relative 'common'

class SQA::Strategy::Stochastic
  extend SQA::Strategy::Common

  OVERSOLD   = 20.0
  OVERBOUGHT = 80.0

  def self.trade(vector)
    prices = prices_with_at_least(vector, 14)
    return :hold unless prices

    stoch_k, stoch_d = stochastic(prices)
    return :hold if stoch_k.nil? || stoch_d.nil? || stoch_k.size < 2

    crossover_signal(stoch_k, stoch_d)
  rescue => e
    warn "Stochastic strategy error: #{e.message}"
    :hold
  end

  # %K and %D series from closing prices. Real high/low are not on the vector,
  # so the price series stands in for high, low and close alike.
  def self.stochastic(prices)
    SQAI.stoch(prices.dup, prices.dup, prices, fastk_period: 14, slowk_period: 3, slowd_period: 3)
  end
  private_class_method :stochastic

  # :buy when %K crosses above %D while oversold, :sell when %K crosses below
  # %D while overbought, :hold otherwise.
  def self.crossover_signal(stoch_k, stoch_d)
    prev_k, current_k = stoch_k.last(2)
    prev_d, current_d = stoch_d.last(2)

    if current_k < OVERSOLD && prev_k <= prev_d && current_k > current_d
      :buy
    elsif current_k > OVERBOUGHT && prev_k >= prev_d && current_k < current_d
      :sell
    else
      :hold
    end
  end
  private_class_method :crossover_signal
end
