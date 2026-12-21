# frozen_string_literal: true

require_relative 'demo_app'

# Everything a daily price history tells about a stock, from an
# SQA::DataFrame of daily bars (timestamp, open/high/low/close_price,
# adj_close_price, volume; oldest first). Used by the price-source demos.
class PriceReport
  include DemoFormat

  # Trading days in a period.
  PERIODS = { '1 week' => 5, '1 month' => 21, '3 months' => 63, '6 months' => 126, '1 year' => 252,
              '3 years' => 756, '5 years' => 1260, '10 years' => 2520 }.freeze
  YEAR = 252

  attr_reader :dates, :closes

  # Prints a title line and every section of a frame's report.
  #
  # @param frame [SQA::DataFrame, nil]
  # @param title [String] the first line: ticker and source
  # @return [PriceReport]
  # @raise [ApiError] when the frame has no bars
  def self.print(frame, title, rows:)
    raise ApiError, "no bars returned for #{title[/\A[^:]+/]}" if frame.nil? || frame.size.zero?

    puts title
    new(frame, rows: rows).tap(&:show)
  end

  # @param frame [SQA::DataFrame]
  # @param rows [Integer, nil] rows in long tables (nil = all)
  def initialize(frame, rows:)
    @rows    = rows
    @dates   = frame['timestamp'].to_a.map { day(it) }
    @opens, @highs, @lows, @closes = %w[open high low close].map { frame["#{it}_price"].to_a.map(&:to_f) }
    @volumes = frame['volume'].to_a.map(&:to_i)
    @adj     = frame.columns.include?('adj_close_price') ? frame['adj_close_price'].to_a.map(&:to_f) : @closes
  end

  # Prints every section.
  def show
    %i[span latest returns ranges volume risk moves yearly monthly].each { send(it) }
  end

  # @return [Array<Float>] daily close-to-close returns
  def daily_returns = @daily_returns ||= @closes.each_cons(2).map { |a, b| (b / a) - 1 }

  # Beta, correlation and relative returns against a benchmark's report,
  # over the days both have.
  #
  # @param other [PriceReport]
  # @param name [String] the benchmark's ticker
  def compare(other, name)
    heading("Against #{name}")
    mine, theirs = aligned_returns(other)
    return puts('  (no common days)') if mine.size < 20

    pairs([['Common trading days', mine.size + 1],
           ["Beta to #{name}", number(covariance(mine, theirs) / variance(theirs))],
           ['Correlation', number(covariance(mine, theirs) / Math.sqrt(variance(mine) * variance(theirs)))]])
    rows = PERIODS.filter_map do |period, days|
      next if days >= [@closes.size, other.closes.size].min

      [period, pct(change(@closes, days)), pct(change(other.closes, days))]
    end
    table(['Return', 'This stock', name], rows)
  end

  private

  def span
    heading('History')
    gaps = @dates.each_cons(2).count { |a, b| (b - a).to_i > 5 }
    pairs([['Daily bars', @closes.size], ['First', @dates.first], ['Last', @dates.last],
           ['Years covered', format('%.1f', (@dates.last - @dates.first).to_i / 365.25)],
           ['Gaps over 5 days', gaps]])
  end

  def latest
    heading('Latest bars')
    rows = (0...@closes.size).to_a.reverse.map do |i|
      [@dates[i], money(@opens[i]), money(@highs[i]), money(@lows[i]), money(@closes[i]), big(@volumes[i]),
       i.positive? ? pct((@closes[i] / @closes[i - 1]) - 1) : '']
    end
    table(%w[Date Open High Low Close Volume Change], limit(rows))
  end

  def returns
    heading('Returns (close to close)')
    rows = PERIODS.filter_map { |period, days| [period, pct(change(@closes, days))] if days < @closes.size }
    ytd = @dates.index { it.year == @dates.last.year }
    rows << ['Year to date', pct((@closes.last / @closes[[ytd - 1, 0].max]) - 1)] if ytd
    rows << ["All (since #{@dates.first})", pct((@closes.last / @closes.first) - 1)]
    rows << ['Yearly, compounded', pct(((@closes.last / @closes.first)**(YEAR.to_f / (@closes.size - 1))) - 1)]
    table(%w[Period Return], rows)
  end

  def ranges
    heading('Ranges')
    last  = @closes.last
    year  = [YEAR, @closes.size].min
    high  = @highs.last(year).max
    low   = @lows.last(year).min
    top   = @highs.each_with_index.max_by(&:first)
    floor = @lows.each_with_index.min_by(&:first)
    pairs([['52-week high', "#{money(high)} (#{pct((last / high) - 1)} from it)"],
           ['52-week low', "#{money(low)} (#{pct((last / low) - 1)} above it)"],
           ['High of the history', "#{money(top[0])} on #{@dates[top[1]]}"],
           ['Low of the history', "#{money(floor[0])} on #{@dates[floor[1]]}"]])
  end

  def volume
    heading('Volume')
    peak = @volumes.each_with_index.max_by(&:first)
    pairs([['Latest', big(@volumes.last)], *[20, 50, YEAR].map { ["#{it}-day average", big(average(@volumes.last(it)))] },
           ['Busiest day', "#{big(peak[0])} on #{@dates[peak[1]]}"]])
  end

  def risk
    heading('Volatility and drawdown')
    peak, trough, depth = max_drawdown
    pairs([*[20, YEAR].map { ["Volatility, #{it} days (yearly)", pct(volatility(daily_returns.last(it)))] },
           ['Volatility, whole history (yearly)', pct(volatility(daily_returns))],
           ['Largest drawdown', "#{pct(depth)} from #{@dates[peak]} to #{@dates[trough]}"],
           ['Below the high of the history', pct((@closes.last / @closes.max) - 1)]])
  end

  def moves
    heading('Biggest daily moves')
    ranked = daily_returns.each_with_index.sort_by(&:first)
    rows = ranked.last(5).reverse.zip(ranked.first(5)).map do |(up, i), (down, j)|
      [@dates[i + 1], pct(up), @dates[j + 1], pct(down)]
    end
    table(%w[Up Change Down Change], rows)
  end

  def yearly
    heading('By year')
    rows = (0...@closes.size).group_by { @dates[it].year }.map do |year, days|
      first, last = days.minmax
      base = first.positive? ? @closes[first - 1] : @opens[first]
      [year, money(base), money(@closes[last]), pct((@closes[last] / base) - 1),
       money(@highs.values_at(*days).max), money(@lows.values_at(*days).min), big(average(@volumes.values_at(*days)))]
    end
    table(%w[Year Start End Return High Low AvgVolume], limit(rows.reverse))
  end

  def monthly
    heading('By month (last 12)')
    months = (0...@closes.size).group_by { @dates[it].strftime('%Y-%m') }.to_a.last(13)
    rows = months.each_cons(2).map do |(_, before), (month, days)|
      [month, money(@closes[days.max]), pct((@closes[days.max] / @closes[before.max]) - 1)]
    end
    table(%w[Month Close Return], rows.reverse)
  end

  # --- arithmetic ----------------------------------------------------------------

  def change(series, days) = (series.last / series[-1 - days]) - 1

  def average(list) = list.empty? ? nil : list.sum.to_f / list.size

  def variance(list)
    mean = average(list)
    list.sum { (it - mean)**2 } / (list.size - 1)
  end

  def covariance(xs, ys)
    mx = average(xs)
    my = average(ys)
    xs.zip(ys).sum { |x, y| (x - mx) * (y - my) } / (xs.size - 1)
  end

  def volatility(list) = list.size < 2 ? nil : Math.sqrt(variance(list) * YEAR)

  # @return [Array(Integer, Integer, Float)] peak index, trough index, depth (negative)
  def max_drawdown
    peak = 0
    worst = [0, 0, 0.0]
    @closes.each_with_index do |close, i|
      peak = i if close > @closes[peak]
      depth = (close / @closes[peak]) - 1
      worst = [peak, i, depth] if depth < worst[2]
    end
    worst
  end

  # Daily returns of both series over their common dates.
  def aligned_returns(other)
    theirs = other.dates.zip(other.closes).to_h
    common = @dates.zip(@closes).select { |date, _| theirs.key?(date) }
    [common, common.map { |date, _| [date, theirs[date]] }]
      .map { |series| series.map(&:last).each_cons(2).map { |a, b| (b / a) - 1 } }
  end
end
