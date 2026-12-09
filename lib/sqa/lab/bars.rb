# lib/sqa/lab/bars.rb
# frozen_string_literal: true

require 'date'

module SQA
  module Lab
    # Daily OHLCV bars, oldest first, as plain parallel arrays.
    #
    # Opens, highs and lows are put on the same (dividend/split adjusted) basis
    # as the closes: the overnight return (previous close -> open) is only
    # meaningful when both prices share a basis.
    Bars = Data.define(:dates, :opens, :highs, :lows, :closes, :volumes) do
      # @param stock [SQA::Stock]
      # @return [Bars]
      def self.from_stock(stock) = from_frame(stock.df)

      # @param frame [SQA::DataFrame, SQA::DataFrame::Table] SQA price columns
      # @return [Bars]
      def self.from_frame(frame)
        data    = frame.respond_to?(:data) ? frame.data : frame
        column  = ->(name) { data.columns.include?(name) ? data[name].to_a : nil }
        closes  = column.call('close_price')
        adjusted = column.call('adj_close_price') || closes

        build(dates: column.call('timestamp'), closes: adjusted,
              opens: rebase(column.call('open_price'), closes, adjusted),
              highs: rebase(column.call('high_price'), closes, adjusted),
              lows: rebase(column.call('low_price'), closes, adjusted),
              volumes: column.call('volume'))
      end

      # Build bars from arrays. Anything but dates and closes is optional;
      # a missing open/high/low falls back to the close.
      # @return [Bars]
      def self.build(dates:, closes:, opens: nil, highs: nil, lows: nil, volumes: nil)
        closes = closes.map(&:to_f)
        bars = new(dates: dates.map { |d| d.is_a?(Date) ? d : Date.parse(d.to_s) },
                   opens: (opens || closes).map(&:to_f), highs: (highs || closes).map(&:to_f),
                   lows: (lows || closes).map(&:to_f), closes: closes,
                   volumes: (volumes || Array.new(closes.size, 0)).map(&:to_f))
        bars.validate!
      end

      # Scale `values` from the raw-close basis onto the adjusted-close basis.
      def self.rebase(values, raw_closes, adjusted_closes)
        return nil if values.nil?
        return values if raw_closes.nil? || raw_closes.equal?(adjusted_closes)

        values.each_with_index.map do |value, i|
          raw = raw_closes[i].to_f
          raw.zero? ? value : value.to_f * adjusted_closes[i].to_f / raw
        end
      end

      def size = closes.size

      # @return [Bars] the bars in `range` (bar indices)
      def slice(range)
        self.class.new(dates: dates[range], opens: opens[range], highs: highs[range],
                       lows: lows[range], closes: closes[range], volumes: volumes[range])
      end

      # Calendar days between the first and last bar.
      def span_days = size < 2 ? 0 : (dates.last - dates.first).to_i

      # Index of the first bar dated on or after `date` (size when none).
      def index_on_or_after(date) = dates.bsearch_index { |d| d >= date } || size

      # @raise [SQA::Lab::Error] when the arrays cannot be backtested
      # @return [self]
      def validate!
        lengths = [dates, opens, highs, lows, closes, volumes].map(&:size).uniq
        raise Error, "bars: column lengths differ (#{lengths.join(', ')})" unless lengths.size == 1
        raise Error, 'bars: need at least 2 bars' if size < 2
        raise Error, 'bars: dates must be strictly ascending (oldest first)' unless dates.each_cons(2).all? { |a, b| a < b }
        raise Error, 'bars: closes and opens must be finite and positive' unless (closes + opens).all? { |p| p.finite? && p.positive? }

        self
      end
    end
  end
end
