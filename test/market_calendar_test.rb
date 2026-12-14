# frozen_string_literal: true

require_relative 'test_helper'

class MarketCalendarTest < Minitest::Test
  Cal = SQA::MarketCalendar

  # 2026-12-07 is a Monday; December is standard time (UTC-5), so 4:30 pm
  # New York is 21:30 UTC.
  def test_weekend_means_fridays_session
    assert_equal Date.new(2026, 12, 11), Cal.last_completed_session(Time.utc(2026, 12, 12, 18)) # Saturday
    assert_equal Date.new(2026, 12, 11), Cal.last_completed_session(Time.utc(2026, 12, 13, 23)) # Sunday
  end

  def test_before_the_close_means_the_previous_weekday
    assert_equal Date.new(2026, 12, 4), Cal.last_completed_session(Time.utc(2026, 12, 7, 15))  # Mon 10 am
    assert_equal Date.new(2026, 12, 7), Cal.last_completed_session(Time.utc(2026, 12, 8, 21, 15)) # Tue 4:15 pm
  end

  def test_after_the_close_and_settling_means_today
    assert_equal Date.new(2026, 12, 7), Cal.last_completed_session(Time.utc(2026, 12, 7, 21, 30)) # Mon 4:30 pm
    assert_equal Date.new(2026, 12, 7), Cal.last_completed_session(Time.utc(2026, 12, 8, 3))     # Mon 10 pm
  end

  def test_daylight_saving_shifts_the_close_by_an_hour
    # July is EDT (UTC-4): 4:30 pm New York is 20:30 UTC.
    assert_equal Date.new(2026, 7, 1), Cal.last_completed_session(Time.utc(2026, 7, 1, 20, 30))
    assert_equal Date.new(2026, 6, 30), Cal.last_completed_session(Time.utc(2026, 7, 1, 20, 29))
    # January is EST (UTC-5): 20:30 UTC is only 3:30 pm.
    assert_equal Date.new(2026, 1, 6), Cal.last_completed_session(Time.utc(2026, 1, 7, 20, 30))
  end

  def test_any_zone_is_accepted
    tokyo = Time.new(2026, 12, 8, 6, 30, 0, '+09:00') # Mon 4:30 pm in New York

    assert_equal Date.new(2026, 12, 7), Cal.last_completed_session(tokyo)
  end

  def test_daylight_saving_boundaries
    assert_equal 8, Cal.nth_sunday(2026, 3, 2)
    assert_equal 1, Cal.nth_sunday(2026, 11, 1)
    refute Cal.daylight_saving?(Time.utc(2026, 3, 8, 6, 59))
    assert Cal.daylight_saving?(Time.utc(2026, 3, 8, 7))
    assert Cal.daylight_saving?(Time.utc(2026, 11, 1, 5, 59))
    refute Cal.daylight_saving?(Time.utc(2026, 11, 1, 6))
  end

  def test_eastern_converts_the_offset
    assert_equal(-5 * 3600, Cal.eastern(Time.utc(2026, 12, 7)).utc_offset)
    assert_equal(-4 * 3600, Cal.eastern(Time.utc(2026, 7, 7)).utc_offset)
  end
end
