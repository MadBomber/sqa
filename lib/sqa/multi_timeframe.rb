# lib/sqa/multi_timeframe.rb
# frozen_string_literal: true

module SQA
  ##
  # MultiTimeframe - Analyze patterns across multiple timeframes
  #
  # Provides methods for:
  # - Timeframe conversion (daily → weekly → monthly)
  # - Multi-timeframe signal confirmation
  # - Trend alignment across timeframes
  # - Support/resistance across timeframes
  #
  # Common timeframe strategy:
  # - Use higher timeframe for trend direction
  # - Use lower timeframe for entry timing
  #
  # @example Multi-timeframe trend alignment
  #   mta = SQA::MultiTimeframe.new(stock: stock)
  #   alignment = mta.trend_alignment
  #   # => { daily: :up, weekly: :up, monthly: :up, aligned: true, direction: :bullish }
  #
  class MultiTimeframe
    # Pure price-series analysis behind the timeframe comparisons.
    module Analysis
      module_function

      # Bars on each side of a local extremum (see .find_levels).
      LEVEL_WINDOW = 5

      # Strategy signal taken in each higher-timeframe trend direction.
      ALIGNED_SIGNALS = { up: :buy, down: :sell }.freeze

      # [price rising?, RSI rising?] => divergence.
      DIVERGENCES = {
        [true, false] => :bearish_divergence,
        [false, true] => :bullish_divergence,
        [true, true] => :no_divergence,
        [false, false] => :no_divergence
      }.freeze

      # Simple trend: the latest price against the mean of the last
      # +lookback+ prices (2% band).
      #
      # @return [Symbol] :up, :down, or :sideways
      def trend_direction(prices, lookback)
        recent = prices.last([lookback, prices.size].min)
        current = recent.last
        avg = recent.sum / recent.size.to_f

        if current > avg * 1.02
          :up
        elsif current < avg * 0.98
          :down
        else
          :sideways
        end
      end

      # +trends+ ({ timeframe => trend }) plus their .alignment.
      def with_alignment(trends)
        trends.merge(alignment(trends.values))
      end

      # Whether every trend agrees, and the shared direction.
      #
      # @param trends [Array<Symbol>]
      # @return [Hash] { aligned: Boolean, direction: :bullish/:bearish/:mixed }
      def alignment(trends)
        all_up = trends.all?(:up)
        all_down = trends.all?(:down)
        direction = if all_up
                      :bullish
                    elsif all_down
                      :bearish
                    else
                      :mixed
                    end

        { aligned: all_up || all_down, direction: direction }
      end

      # :up when the latest price is above the mean of the last 10, else :down.
      def higher_trend(prices)
        recent = prices.last(10)
        prices.last > recent.sum / recent.size.to_f ? :up : :down
      end

      # Price vs RSI(14) direction over the last 10 periods, or nil when
      # there are too few prices (or RSI values) to compare.
      #
      # @return [Symbol, nil]
      def divergence(prices)
        return nil if prices.size < 20

        rsi = SQAI.rsi(prices, period: 14)
        return nil if rsi.size < 20

        DIVERGENCES[[prices[-1] > prices[-10], rsi[-1] > rsi[-10]]]
      end

      # Two or more agreeing signals confirm a :buy or :sell.
      #
      # @param signals [Array<Symbol>]
      # @return [Hash] { confirmed: Boolean, consensus: Symbol }
      def consensus(signals)
        buy_count = signals.count(:buy)
        sell_count = signals.count(:sell)
        consensus = if buy_count >= 2
                      :buy
                    elsif sell_count >= 2
                      :sell
                    else
                      :hold
                    end

        { confirmed: buy_count >= 2 || sell_count >= 2, consensus: consensus }
      end

      # Support and resistance levels of +prices+, each tagged with +timeframe+.
      #
      # @return [Hash] { support: [{ price:, timeframe: }], resistance: [...] }
      def tagged_levels(prices, timeframe)
        find_levels(prices).transform_values { |level_prices| tag_levels(level_prices, timeframe) }
      end

      def tag_levels(level_prices, timeframe)
        level_prices.map { |price| { price: price, timeframe: timeframe } }
      end

      # Find support/resistance levels using local extrema
      #
      # @param prices [Array<Float>] Price array
      # @return [Hash] Support and resistance levels
      def find_levels(prices)
        return { support: [], resistance: [] } if prices.size < 20

        { support: local_extremes(prices, :<=), resistance: local_extremes(prices, :>=) }
      end

      # Prices that compare true (by +comparison+, e.g. :<= for a minimum)
      # against every price within LEVEL_WINDOW bars on both sides.
      def local_extremes(prices, comparison)
        (LEVEL_WINDOW...(prices.size - LEVEL_WINDOW)).filter_map do |idx|
          prices[idx] if extreme?(prices, idx, comparison)
        end
      end

      def extreme?(prices, idx, comparison)
        current = prices[idx]
        neighbors = prices[(idx - LEVEL_WINDOW)...idx] + prices[(idx + 1)..(idx + LEVEL_WINDOW)]
        neighbors.all? { |price| current.public_send(comparison, price) }
      end

      # Cluster similar levels across timeframes
      #
      # @param levels [Array<Hash>] Levels with { price:, timeframe: }
      # @param tolerance [Float] Price tolerance
      # @return [Array<Hash>] Clustered levels, strongest (most timeframes) first
      def cluster_levels(levels, tolerance)
        levels.each_with_object([]) { |level, clusters| add_to_clusters(clusters, level, tolerance) }
              .sort_by { |cluster| -cluster[:count] }
      end

      # Add +level+ to the first cluster within +tolerance+ of its price, or
      # start a new cluster.
      def add_to_clusters(clusters, level, tolerance)
        price = level[:price]
        cluster = clusters.find { |candidate| (candidate[:price] - price).abs / candidate[:price] < tolerance }
        return clusters << { price: price, timeframes: [level[:timeframe]], count: 1 } unless cluster

        join_cluster(cluster, level)
      end

      # Add +level+ to +cluster+, updating its count and average price.
      def join_cluster(cluster, level)
        count = cluster[:count] + 1
        cluster[:timeframes] << level[:timeframe]
        cluster[:count] = count
        cluster[:price] = ((cluster[:price] * (count - 1)) + level[:price]) / count
      end
    end

    # Indicators #indicators can calculate.
    INDICATORS = %i[sma ema rsi macd].freeze

    attr_reader :stock, :timeframes

    ##
    # Initialize multi-timeframe analyzer
    #
    # @param stock [SQA::Stock] Stock object with daily data
    #
    def initialize(stock:)
      @stock = stock
      @timeframes = {}

      # Convert daily data to other timeframes
      convert_timeframes
    end

    ##
    # Convert daily data to weekly and monthly
    #
    def convert_timeframes
      daily_data = @stock.df.data

      @timeframes[:daily] = daily_data
      @timeframes[:weekly] = resample(daily_data, period: 5)
      @timeframes[:monthly] = resample(daily_data, period: 21)
    end

    ##
    # Check trend alignment across timeframes
    #
    # @param lookback [Integer] Periods to look back for trend
    # @return [Hash] Trend direction (:up, :down, :sideways) for each timeframe,
    #   plus aligned: [Boolean] and direction: (:bullish, :bearish or :mixed)
    #
    def trend_alignment(lookback: 20)
      Analysis.with_alignment(prices_by_timeframe.transform_values { |prices| Analysis.trend_direction(prices, lookback) })
    end

    ##
    # Generate multi-timeframe signal
    #
    # Uses higher timeframe for trend, lower for timing.
    #
    # @param strategy_class [Class] Strategy to apply
    # @param higher_timeframe [Symbol] Timeframe for trend (:weekly, :monthly)
    # @param lower_timeframe [Symbol] Timeframe for entry (:daily, :weekly)
    # @return [Symbol] :buy, :sell, or :hold
    #
    def signal(strategy_class:, higher_timeframe: :weekly, lower_timeframe: :daily)
      higher_trend = Analysis.higher_trend(@timeframes[higher_timeframe]["adj_close_price"].to_a)
      lower_signal = strategy_class.trade(create_vector(@timeframes[lower_timeframe]))

      # Combine: only take trades aligned with higher timeframe
      lower_signal == Analysis::ALIGNED_SIGNALS[higher_trend] ? lower_signal : :hold
    end

    ##
    # Find support/resistance levels across timeframes
    #
    # Levels that appear on multiple timeframes are stronger.
    #
    # @param tolerance [Float] Price tolerance for matching levels (default: 0.02 for 2%)
    # @return [Hash] Support and resistance levels
    #
    def support_resistance(tolerance: 0.02)
      tagged = prices_by_timeframe.map { |timeframe, prices| Analysis.tagged_levels(prices, timeframe) }

      # Find levels that appear on multiple timeframes
      {
        support: Analysis.cluster_levels(tagged.flat_map { |levels| levels[:support] }, tolerance),
        resistance: Analysis.cluster_levels(tagged.flat_map { |levels| levels[:resistance] }, tolerance),
        current_price: @stock.df.data["adj_close_price"].to_a.last
      }
    end

    ##
    # Calculate indicators for each timeframe
    #
    # @param indicator [Symbol] Indicator to calculate
    # @param options [Hash] Indicator options
    # @return [Hash] Indicator values for each timeframe (nil values for an
    #   unknown indicator; timeframes too short for the period are left out)
    #
    def indicators(indicator:, **)
      known = INDICATORS.include?(indicator)

      prices_by_timeframe.each_with_object({}) do |(timeframe, prices), results|
        results[timeframe] = (SQAI.public_send(indicator, prices, **) if known)
      rescue SQA::TAI::InvalidParameterError
        # Too few bars on this timeframe for the requested period; skip it.
        next
      end
    end

    ##
    # Detect divergence across timeframes
    #
    # Divergence occurs when price and indicator move in opposite directions.
    #
    # @return [Hash] Divergence information
    #
    def detect_divergence
      prices_by_timeframe.filter_map do |timeframe, prices|
        divergence = Analysis.divergence(prices)
        [timeframe, divergence] if divergence
      end.to_h
    end

    ##
    # Check if timeframes confirm each other
    #
    # @param strategy_class [Class] Strategy to use
    # @return [Hash] Confirmation status
    #
    def confirmation(strategy_class:)
      signals = @timeframes.transform_values { |data| strategy_class.trade(create_vector(data)) }

      # Check agreement
      { signals: signals }.merge(Analysis.consensus(signals.values))
    end

    private

    ##
    # Adjusted close prices of each timeframe
    #
    # @return [Hash{Symbol => Array<Float>}]
    #
    def prices_by_timeframe
      @timeframes.transform_values { |data| data["adj_close_price"].to_a }
    end

    ##
    # Resample daily data to longer timeframes
    #
    # @param daily_data [SQA::DataFrame::Table] Daily data
    # @param period [Integer] Number of days per period
    # @return [SQA::DataFrame::Table] Resampled data
    #
    def resample(daily_data, period:)
      # OHLC would be better, but we'll use close for simplicity
      SQA::DataFrame.new(
        {
          "adj_close_price" => daily_data["adj_close_price"].to_a.each_slice(period).map(&:last),
          "volume" => daily_data["volume"].to_a.each_slice(period).map(&:sum)
        }
      ).data
    end

    ##
    # Create vector for strategy from timeframe data
    #
    # @param data [SQA::DataFrame::Table] Timeframe data
    # @return [OpenStruct] Vector for strategy
    #
    def create_vector(data)
      prices = data["adj_close_price"].to_a

      require 'ostruct'
      OpenStruct.new(
        prices: prices,
        close: prices.last,
        rsi: last_indicator_value(:rsi, prices, period: 14),
        sma_20: last_indicator_value(:sma, prices, period: 20),
        ema_12: last_indicator_value(:ema, prices, period: 12)
      )
    end

    ##
    # Latest value of an indicator, or nil when the series is shorter than
    # the indicator's period.
    #
    def last_indicator_value(name, prices, **)
      SQAI.public_send(name, prices, **).last
    rescue SQA::TAI::InvalidParameterError
      nil
    end
  end
end
