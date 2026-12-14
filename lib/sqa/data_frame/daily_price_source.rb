# lib/sqa/data_frame/daily_price_source.rb
# frozen_string_literal: true

#
# Shared .recent(ticker, full:, from_date:) template for daily-price sources
# (Stooq, FMP) that don't provide a distinct split/dividend-adjusted close
# and support a compact/full/from_date fetch window. `extend` this and
# provide:
#   - a COMPACT_DAYS constant (calendar days requested for a compact fetch)
#   - a private .fetch_dataframe(ticker, start_date:) class method
#
class SQA::DataFrame
  # The window a price source's .recent is asked for: the keywords every
  # adapter's .recent(ticker, full:, from_date:) accepts. Unknown keywords
  # raise ArgumentError, as a keyword list would.
  #
  # full      Boolean whether to fetch full available history (truthy) or
  #                   just a compact recent window (nil/false, the default)
  # from_date Date    optional; fetch data strictly AFTER this date (for
  #                   incremental updates). Overrides full and compact.
  FetchWindow = ::Data.define(:full, :from_date) do
    def initialize(full: nil, from_date: nil) = super

    # @param compact_days [Integer] calendar days a compact fetch covers
    # @param today [Date]
    # @return [Date, nil] where the request starts: from_date when given,
    #   nil (no lower bound) for full history, else compact_days ago
    def start_date(compact_days, today: Date.today)
      return from_date if from_date

      today - compact_days unless full
    end

    # Excludes the from_date itself (> not >=) so an incremental update that
    # overlaps the last cached day doesn't reintroduce a duplicate row.
    #
    # @param table [SQA::DataFrame::Table] rows with a "timestamp" column
    # @return [SQA::DataFrame::Table] the rows strictly after from_date
    def trim(table)
      return table unless from_date

      boundary = from_date.to_s
      table.filter { |row| row["timestamp"] > boundary }
    end
  end

  module DailyPriceSource
    # Get recent daily data.
    #
    # ticker    String  the security to retrieve
    # window    Hash    full: / from_date: (see FetchWindow); a compact
    #                   fetch covers the last COMPACT_DAYS days
    #
    # Returns: SQA::DataFrame sorted ASCENDING (oldest to newest) for TA-Lib.
    def recent(ticker, **window)
      fetch_window = FetchWindow.new(**window)
      sqa_df = fetch_dataframe(ticker, start_date: fetch_window.start_date(self::COMPACT_DAYS))

      DailyPriceSource.finish(sqa_df, fetch_window)
    end

    # Trims a fetched frame to the window, adds adj_close_price as a copy of
    # close_price (these sources have no adjusted close, and strategies
    # expect the column) and sorts it ascending (oldest first) for TA-Lib.
    #
    # @param sqa_df [SQA::DataFrame] as fetched
    # @param window [FetchWindow]
    # @return [SQA::DataFrame] sqa_df, its data replaced
    def self.finish(sqa_df, window)
      data = window.trim(sqa_df.data)
      data = data.with_columns(data["close_price"].alias("adj_close_price"))
      sqa_df.data = data.sort("timestamp", descending: false)

      sqa_df
    end
  end
end
