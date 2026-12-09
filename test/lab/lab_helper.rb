# frozen_string_literal: true

require_relative '../test_helper'

# Deterministic synthetic price history for SQA::Lab tests -- no network.
module LabFixtures
  module_function

  # @return [Array<Date>] `count` consecutive weekdays
  def weekdays(count, start: Date.new(2018, 1, 2))
    dates = []
    day = start
    while dates.size < count
      dates << day unless day.saturday? || day.sunday?
      day += 1
    end
    dates
  end

  # A random walk with slowly drifting trend: trends persist long enough for
  # trend-following to have something to find.
  def trending_bars(count = 1600, seed: 7)
    rng = Random.new(seed)
    price = 100.0
    trend = 0.0
    rows = weekdays(count).map do |date|
      trend = (0.97 * trend) + (0.0006 * (rng.rand - 0.5))
      open  = price * (1 + (0.004 * (rng.rand - 0.5)))
      close = open * (1 + trend + (0.02 * (rng.rand - 0.5)))
      price = close
      [date, open, [open, close].max * 1.004, [open, close].min * 0.996, close]
    end
    from_rows(rows)
  end

  def from_rows(rows)
    dates, opens, highs, lows, closes = rows.transpose
    SQA::Lab::Bars.build(dates: dates, opens: opens, highs: highs, lows: lows, closes: closes)
  end

  # Bars from explicit [open, close] pairs (high/low = the bar's range).
  def simple_bars(pairs)
    dates = weekdays(pairs.size)
    from_rows(pairs.each_with_index.map { |(open, close), i| [dates[i], open, [open, close].max, [open, close].min, close] })
  end

  def sma_signal = ->(bars, fast, slow) { SQA::Lab::Signals.sma_cross(bars, fast: fast, slow: slow) }
end
