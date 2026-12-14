# lib/sqa/strategy/bollinger_bands.rb
# frozen_string_literal: true

# Bollinger Bands trading strategy
# Buy when price touches lower band (oversold)
# Sell when price touches upper band (overbought)
#
require_relative 'common'

class SQA::Strategy::BollingerBands
  extend SQA::Strategy::Common

  PERIOD  = 20
  STD_DEV = 2.0

  def self.trade(vector)
    prices = prices_with_at_least(vector, PERIOD)
    return :hold unless prices

    upper, _middle, lower = SQAI.bbands(prices, period: PERIOD, nbdev_up: STD_DEV, nbdev_down: STD_DEV)
    return :hold if upper.nil? || lower.nil?

    band_signal(prices.last, upper.last, lower.last)
  rescue => e
    warn "BollingerBands strategy error: #{e.message}"
    :hold
  end

  # :buy at or below the lower band (oversold), :sell at or above the upper
  # band (overbought), :hold between the bands.
  def self.band_signal(price, upper_band, lower_band)
    if    price <= lower_band then :buy
    elsif price >= upper_band then :sell
    else  :hold
    end
  end
  private_class_method :band_signal
end
