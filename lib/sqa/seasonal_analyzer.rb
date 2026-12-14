# frozen_string_literal: true

# SQA::SeasonalAnalyzer - Detect seasonal and cyclical patterns
#
# Many stocks exhibit seasonal behavior:
# - Retail stocks: Holiday shopping (Q4)
# - Tax prep: Q1/Q4 surge
# - Energy: Summer driving season
# - Agriculture: Planting/harvest cycles
#
# This module identifies which months/quarters patterns are valid.
#
# Example:
#   seasonal = SQA::SeasonalAnalyzer.analyze(stock)
#   # => { best_months: [10, 11, 12], worst_months: [5, 6], ... }

module SQA
  module SeasonalAnalyzer
    # Context flags reported by .context_for_date, each true in these months.
    SEASON_MONTHS = {
      is_year_end: [11, 12],
      is_year_start: [1, 2],
      is_holiday_season: [11, 12],
      is_earnings_season: [1, 4, 7, 10]
    }.freeze

    class << self
      # Analyze seasonal performance patterns
      #
      # @param stock [SQA::Stock] Stock to analyze
      # @return [Hash] Seasonal performance metadata
      #
      def analyze(stock)
        dates, prices = dates_and_prices(stock.df)
        monthly_returns = calculate_monthly_returns(dates, prices)
        quarterly_returns = calculate_quarterly_returns(dates, prices)

        { monthly_returns: monthly_returns, quarterly_returns: quarterly_returns }
          .merge(rankings(monthly_returns, quarterly_returns),
                 has_seasonal_pattern: detect_seasonality?(monthly_returns))
      end

      # Best and worst three months and two quarters by average return.
      #
      # @param monthly_returns [Hash] Monthly return statistics
      # @param quarterly_returns [Hash] Quarterly return statistics
      # @return [Hash] { best_months:, worst_months:, best_quarters:, worst_quarters: }
      #
      def rankings(monthly_returns, quarterly_returns)
        ranked_months = rank_months(monthly_returns)
        ranked_quarters = rank_quarters(quarterly_returns)

        {
          best_months: ranked_months.first(3),
          worst_months: ranked_months.last(3),
          best_quarters: ranked_quarters.first(2),
          worst_quarters: ranked_quarters.last(2)
        }
      end

      # Parsed dates and adjusted close prices of +df+ (the date column may be
      # named 'date' or 'timestamp').
      #
      # @param df [SQA::DataFrame]
      # @return [Array(Array<Date>, Array<Float>)]
      #
      def dates_and_prices(df)
        date_column = df.data.columns.include?("date") ? "date" : "timestamp"
        dates = df[date_column].to_a.map { |d| Date.parse(d.to_s) }

        [dates, df["adj_close_price"].to_a]
      end

      # Filter data by calendar months
      #
      # @param stock [SQA::Stock] Stock to analyze
      # @param months [Array<Integer>] Months to include (1-12)
      # @return [Hash] Filtered data
      #
      def filter_by_months(stock, months)
        dates, prices = dates_and_prices(stock.df)
        indices = dates.each_index.select { |i| months.include?(dates[i].month) }

        {
          indices: indices,
          dates: dates.values_at(*indices),
          prices: prices.values_at(*indices)
        }
      end

      # Filter data by quarters
      #
      # @param stock [SQA::Stock] Stock to analyze
      # @param quarters [Array<Integer>] Quarters to include (1-4)
      # @return [Hash] Filtered data
      #
      def filter_by_quarters(stock, quarters)
        quarter_months = {
          1 => [1, 2, 3],
          2 => [4, 5, 6],
          3 => [7, 8, 9],
          4 => [10, 11, 12]
        }

        months = quarters.flat_map { |q| quarter_months[q] }
        filter_by_months(stock, months)
      end

      # Detect if stock has seasonal pattern
      #
      # @param monthly_returns [Hash] Monthly return statistics
      # @return [Boolean] True if significant seasonal pattern exists
      #
      def detect_seasonality?(monthly_returns)
        # If standard deviation of monthly returns is high, likely seasonal
        std_dev(monthly_returns.values.map { |stats| stats[:avg_return] }) > 2.0
      end

      # Population standard deviation of +values+.
      #
      # @param values [Array<Float>]
      # @return [Float]
      #
      def std_dev(values)
        Math.sqrt(variance(values))
      end

      # Population variance of +values+.
      #
      # @param values [Array<Float>]
      # @return [Float]
      #
      def variance(values)
        mean = values.sum / values.size
        values.map { |value| (value - mean)**2 }.sum / values.size
      end

      # Get seasonal context for a specific date
      #
      # @param date [Date] Date to check
      # @return [Hash] Seasonal context
      #
      def context_for_date(date)
        month   = date.month
        quarter = quarter_of(month)
        {
          month: month,
          quarter: quarter,
          month_name: Date::MONTHNAMES[month],
          quarter_name: "Q#{quarter}"
        }.merge(SEASON_MONTHS.transform_values { |months| months.include?(month) })
      end

      # Calendar quarter (1-4) of a month (1-12).
      def quarter_of(month)
        ((month - 1) / 3) + 1
      end

      private

      # Calculate average returns by month
      def calculate_monthly_returns(dates, prices)
        monthly_data = group_returns_by_period(dates, prices, &:month)
        build_period_stats(1..12, monthly_data)
      end

      # Calculate average returns by quarter
      def calculate_quarterly_returns(dates, prices)
        quarterly_data = group_returns_by_period(dates, prices) { |date| quarter_of(date.month) }
        build_period_stats(1..4, quarterly_data)
      end

      # Group day-over-day percentage returns by a calendar period (month or
      # quarter), as derived from each day's date by the given block.
      def group_returns_by_period(dates, prices)
        period_data = Hash.new { |h, k| h[k] = [] }

        dates.each_cons(2).with_index do |(_d_1, d_2), i|
          period_data[yield(d_2)] << daily_return_pct(prices, i)
        end

        period_data
      end

      # Percent change from prices[i] to prices[i + 1].
      def daily_return_pct(prices, i)
        ((prices[i + 1] - prices[i]) / prices[i] * 100.0)
      end

      # Build the avg_return/count/positive_days/negative_days stats hash
      # for every period in `period_range`, defaulting to zeros when a
      # period has no observed returns.
      def build_period_stats(period_range, period_data)
        result = {}

        period_range.each do |period|
          returns = period_data[period]
          result[period] = period_returns_stats(returns)
        end

        result
      end

      # Stats for a single period's collected returns (or zeroed defaults)
      def period_returns_stats(returns)
        return { avg_return: 0.0, count: 0, positive_days: 0, negative_days: 0 } if returns.empty?

        {
          avg_return: returns.sum / returns.size,
          count: returns.size,
          positive_days: returns.count(&:positive?),
          negative_days: returns.count(&:negative?)
        }
      end

      # Rank months by performance
      def rank_months(monthly_returns)
        monthly_returns.sort_by { |_month, stats| -stats[:avg_return] }.map(&:first)
      end

      # Rank quarters by performance
      def rank_quarters(quarterly_returns)
        quarterly_returns.sort_by { |_quarter, stats| -stats[:avg_return] }.map(&:first)
      end
    end
  end
end
