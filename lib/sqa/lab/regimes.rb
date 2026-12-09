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
      # @return [Array<Bucket>] buckets with fewer than 2 bars are omitted
      def analyze(returns, bars, trend_window: TREND_WINDOW, vol_window: VOL_WINDOW)
        ppy   = Stats.periods_per_year(bars.dates)
        masks = year_masks(bars.dates) + trend_masks(bars.closes, trend_window) + volatility_masks(bars.closes, vol_window)

        masks.filter_map { |group, label, mask| bucket(group, label, returns, mask, ppy) }
      end

      def year_masks(dates)
        dates.map(&:year).uniq.sort.map { |year| ['By Year', year.to_s, dates.map { |d| d.year == year }] }
      end

      def trend_masks(closes, window)
        average = rolling(closes, window) { |slice| slice.sum / slice.size }
        [['Trend', "Bull (close > MA#{window})", closes.each_index.map { |i| average[i] && closes[i] > average[i] }],
         ['Trend', "Bear (close <= MA#{window})", closes.each_index.map { |i| average[i] && closes[i] <= average[i] }]]
      end

      def volatility_masks(closes, window)
        changes = closes.each_with_index.map { |close, i| i.zero? ? 0.0 : Math.log(close / closes[i - 1]) }
        vol     = rolling(changes, window) { |slice| Stats.stddev(slice) }
        median  = Benchmark.percentile(vol.compact.sort, 50)
        [['Volatility', 'High vol (> median)', vol.map { |v| v && v > median }],
         ['Volatility', 'Low vol (<= median)', vol.map { |v| v && v <= median }]]
      end

      # Trailing-window statistic; nil until the window is full.
      def rolling(values, window)
        values.each_index.map { |i| i + 1 >= window ? yield(values[(i + 1 - window)..i]) : nil }
      end

      def bucket(group, label, returns, mask, periods_per_year)
        picked = returns.each_index.filter_map { |i| returns[i] if mask[i] }
        return nil if picked.size < 2

        curve = Stats.equity(picked)
        Bucket.new(group: group, label: label,
                   annual_return: Stats.annualize(curve.last, picked.size, periods_per_year),
                   annual_volatility: Stats.stddev(picked) * Math.sqrt(periods_per_year),
                   sharpe: Stats.sharpe(picked, periods_per_year), max_drawdown: Stats.max_drawdown(curve),
                   time_share: picked.size.to_f / returns.size)
      end
    end
  end
end
