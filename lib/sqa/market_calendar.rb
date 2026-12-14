# lib/sqa/market_calendar.rb
# frozen_string_literal: true

require 'date'

module SQA
  # When a new daily bar can exist.
  #
  # US equity markets close at 4 pm New York time on weekdays; a daily bar is
  # complete only after that close (plus a few minutes for data providers to
  # publish it). SQA::Stock asks this module for the last completed session so
  # it never asks a provider for a bar that cannot exist yet -- on weekends, in
  # the evening, or before the close.
  #
  # Exchange holidays are not modeled: on a holiday this still expects that
  # day's bar, and SQA::Stock's recheck interval (`price_recheck_minutes`)
  # keeps the resulting check from repeating.
  #
  # Pure functions of the time given, so every rule can be tested without a
  # clock.
  module MarketCalendar
    CLOSE_HOUR     = 16 # 4 pm, New York time
    SETTLE_MINUTES = 30 # time providers take to publish the closing bar

    EASTERN_STANDARD = -5 * 3600 # EST, UTC-5
    EASTERN_DAYLIGHT = -4 * 3600 # EDT, UTC-4

    module_function

    # The most recent weekday whose closing bar has been published.
    #
    # @param now [Time] any zone; converted to New York time
    # @return [Date]
    #
    # @example
    #   # Saturday afternoon: Friday's session
    #   SQA::MarketCalendar.last_completed_session(Time.utc(2026, 12, 12, 18))
    #   # => #<Date: 2026-12-11>
    def last_completed_session(now = Time.now)
      local = eastern(now)
      date  = local.to_date
      date -= 1 unless weekday?(date) && settled?(local)
      date -= 1 until weekday?(date)
      date
    end

    # @param time [Time]
    # @return [Time] the same instant in New York time
    def eastern(time)
      utc = time.getutc
      utc.getlocal(daylight_saving?(utc) ? EASTERN_DAYLIGHT : EASTERN_STANDARD)
    end

    # US daylight saving time: from 2 am local on the second Sunday in March
    # to 2 am local on the first Sunday in November.
    #
    # @param utc [Time] a UTC time
    # @return [Boolean]
    def daylight_saving?(utc)
      year   = utc.year
      starts = Time.utc(year, 3, nth_sunday(year, 3, 2), 7) # 2 am EST
      ends   = Time.utc(year, 11, nth_sunday(year, 11, 1), 6) # 2 am EDT
      utc >= starts && utc < ends
    end

    # @param year [Integer]
    # @param month [Integer]
    # @param nth [Integer] 1 for the first Sunday, 2 for the second, ...
    # @return [Integer] the day of the month
    def nth_sunday(year, month, nth)
      first = Date.new(year, month, 1)
      first.day + ((7 - first.wday) % 7) + (7 * (nth - 1))
    end

    # @param date [Date]
    # @return [Boolean] Monday through Friday
    def weekday?(date) = date.wday.between?(1, 5)

    # @param local [Time] a New York time
    # @return [Boolean] true once that day's closing bar is published
    def settled?(local)
      minutes = (local.hour * 60) + local.min
      minutes >= (CLOSE_HOUR * 60) + SETTLE_MINUTES
    end
  end
end
