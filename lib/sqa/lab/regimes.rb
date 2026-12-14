# lib/sqa/lab/regimes.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Splits a strategy's returns by market condition, to show WHERE the
    # performance came from: one good year, bull markets only, calm markets only.
    module Regimes
      TREND_WINDOW = 200 # bars: the classic 200-day moving average
      VOL_WINDOW   = 21  # bars: about one trading month

      Bucket = Data.define(:group, :label, :annual_return, :annual_volatility, :sharpe, :max_drawdown, :time_share)

      module_function

      # @param returns [Array<Float>] strategy return per bar
      # @param bars [Bars] the bars those returns were earned on
      # @param trend_window [Integer] moving-average bars for the trend split
      # @param vol_window [Integer] bars of the rolling volatility for the high/low volatility split
      # @return [Array<Bucket>] buckets with fewer than 2 bars are omitted
      def analyze(returns, bars, trend_window: TREND_WINDOW, vol_window: VOL_WINDOW)
        ppy   = Stats.periods_per_year(bars.dates)
        masks = year_masks(bars.dates) + trend_masks(bars.closes, trend_window) + volatility_masks(bars.closes, vol_window)

        masks.filter_map { |group, label, mask| bucket(group, label, returns, mask, ppy) }
      end

      def year_masks(dates)
        dates.map(&:year).uniq.sort.map { |year| ['By Year', year.to_s, year_mask(dates, year)] }
      end

      def year_mask(dates, year) = dates.map { |date| date.year == year }

      def trend_masks(closes, window)
        pairs = closes.zip(rolling(closes, window) { |slice| slice.sum / slice.size })
        [['Trend', "Bull (close > MA#{window})", pairs.map { |close, average| average && close > average }],
         ['Trend', "Bear (close <= MA#{window})", pairs.map { |close, average| average && close <= average }]]
      end

      def volatility_masks(closes, window)
        vol    = rolling(log_changes(closes), window) { |slice| Stats.stddev(slice) }
        median = Benchmark.percentile(vol.compact.sort, 50)
        [['Volatility', 'High vol (> median)', vol.map { |v| v && v > median }],
         ['Volatility', 'Low vol (<= median)', vol.map { |v| v && v <= median }]]
      end

      # Log return of each close over the one before it (0.0 for the first bar).
      def log_changes(closes)
        closes.each_with_index.map { |close, i| i.zero? ? 0.0 : Math.log(close / closes[i - 1]) }
      end

      # Trailing-window statistic; nil until the window is full.
      def rolling(values, window)
        values.each_index.map { |i| i + 1 >= window ? yield(values[(i + 1 - window)..i]) : nil }
      end

      def bucket(group, label, returns, mask, periods_per_year)
        picked = returns.each_index.filter_map { |i| returns[i] if mask[i] }
        count  = picked.size
        return nil if count < 2

        Bucket.new(group: group, label: label, **bucket_stats(picked, periods_per_year),
                   time_share: count.to_f / returns.size)
      end

      # Annualized return, volatility and Sharpe, and max drawdown of `picked` returns.
      def bucket_stats(picked, periods_per_year)
        curve = Stats.equity(picked)
        { annual_return: Stats.annualize(curve.last, picked.size, periods_per_year),
          annual_volatility: Stats.stddev(picked) * Math.sqrt(periods_per_year),
          sharpe: Stats.sharpe(picked, periods_per_year), max_drawdown: Stats.max_drawdown(curve) }
      end
    end
  end
end
