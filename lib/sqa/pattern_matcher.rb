# lib/sqa/pattern_matcher.rb
# frozen_string_literal: true

module SQA
  ##
  # PatternMatcher - Find similar historical patterns
  #
  # Provides methods for:
  # - Pattern similarity search (nearest-neighbor)
  # - Shape-based pattern matching
  # - Predict future moves based on similar past patterns
  # - Pattern clustering
  #
  # Uses techniques:
  # - Euclidean distance
  # - Dynamic Time Warping (DTW)
  # - Pearson correlation
  #
  # @example Find similar patterns
  #   matcher = SQA::PatternMatcher.new(stock: stock)
  #   similar = matcher.find_similar(lookback: 10, num_matches: 5)
  #   # Returns 5 most similar historical 10-day patterns
  #
  class PatternMatcher
    attr_reader :stock, :prices

    ##
    # Initialize pattern matcher
    #
    # @param stock [SQA::Stock] Stock object
    #
    def initialize(stock:)
      @stock = stock
      @prices = stock.df.data["adj_close_price"].to_a
    end

    ##
    # Find similar historical patterns to current pattern
    #
    # @param lookback [Integer] Pattern length (days)
    # @param num_matches [Integer] Number of similar patterns to find
    # @param method [Symbol] Distance method (:euclidean, :dtw, :correlation)
    # @param normalize [Boolean] Normalize patterns before comparison
    # @return [Array<Hash>] Similar patterns with metadata
    #
    def find_similar(lookback: 10, num_matches: 5, method: :euclidean, normalize: true)
      return [] if @prices.size < lookback * 2

      spec = SearchSpec.new(lookback: lookback, metric: method, normalize: normalize)
      current_pattern = spec.shape(@prices[-lookback..])

      similarities = spec.candidate_starts(@prices.size).filter_map do |start_idx|
        build_similarity_candidate(start_idx, spec, current_pattern)
      end

      similarities.sort_by { |s| s[:distance] }.first(num_matches)
    end

    ##
    # Predict future price movement based on similar patterns
    #
    # @param lookback [Integer] Pattern length
    # @param forecast_periods [Integer] Periods to forecast
    # @param num_matches [Integer] Number of similar patterns to use
    # @return [Hash] Forecast with confidence intervals
    #
    def forecast(lookback: 10, forecast_periods: 5, num_matches: 10)
      similar = find_similar(lookback: lookback, num_matches: num_matches)

      return nil if similar.empty?

      # Re-measure each match's outcome over the requested forecast horizon.
      # find_similar's own future_return covers `lookback` periods, which is
      # not what the caller asked to forecast.
      future_returns = similar.filter_map do |s|
        future_outcome(s[:start_index], lookback, forecast_periods)&.fetch(:future_return)
      end

      build_forecast(similar, future_returns, @prices.last)
    end

    # Chart pattern name => private detector method
    CHART_DETECTORS = {
      double_top: :detect_double_top,
      double_bottom: :detect_double_bottom,
      head_and_shoulders: :detect_head_shoulders,
      triangle: :detect_triangle
    }.freeze

    ##
    # Detect chart patterns (head & shoulders, double top, etc.)
    #
    # @param pattern_type [Symbol] Pattern to detect
    # @return [Array<Hash>] Detected patterns
    #
    def detect_chart_pattern(pattern_type)
      detector = CHART_DETECTORS[pattern_type]
      detector ? send(detector) : []
    end

    ##
    # Cluster patterns by similarity
    #
    # @param pattern_length [Integer] Length of patterns
    # @param num_clusters [Integer] Number of clusters
    # @return [Array<Array<Hash>>] Clusters of similar patterns
    #
    def cluster_patterns(pattern_length: 10, num_clusters: 5)
      return [] if @prices.size < pattern_length * num_clusters

      patterns = extract_all_patterns(pattern_length)
      centroids = patterns.sample(num_clusters).map { |p| p[:pattern] }

      # Simple k-means clustering
      kmeans(patterns, centroids, pattern_length).reject(&:empty?)
    end

    ##
    # Calculate pattern strength/quality
    #
    # @param pattern [Array<Float>] Price pattern
    # @return [Hash] Pattern quality metrics
    #
    def pattern_quality(pattern)
      return nil if pattern.size < 3

      volatility = PatternMath.standard_deviation(PatternMath.returns(pattern))
      # Smoothness: how linear is the trend?
      smoothness = PatternMath.pearson_correlation((0...pattern.size).to_a, pattern).abs

      {
        trend: PatternMath.trend(pattern),
        volatility: volatility,
        smoothness: smoothness,
        strength: smoothness * (1 - volatility) # Combined metric
      }
    end

    private

    ##
    # Extract every pattern_length-window pattern from the price series,
    # normalized for clustering plus the raw values for reference.
    #
    def extract_all_patterns(pattern_length)
      (@prices.size - pattern_length).times.map do |start_idx|
        pattern = @prices[start_idx, pattern_length]
        {
          start_index: start_idx,
          pattern: PatternMath.normalize(pattern),
          raw_pattern: pattern
        }
      end
    end

    ##
    # Run a fixed number of k-means iterations and return the final clusters
    #
    def kmeans(patterns, centroids, pattern_length)
      clusters = []

      10.times do
        clusters = assign_patterns_to_clusters(patterns, centroids, centroids.size)
        centroids = update_cluster_centroids(clusters, centroids, pattern_length)
      end

      clusters
    end

    ##
    # Assign each pattern to its nearest centroid (one k-means iteration step)
    #
    def assign_patterns_to_clusters(patterns, centroids, num_clusters)
      clusters = Array.new(num_clusters) { [] }

      patterns.each do |pattern|
        clusters[PatternMath.nearest_index(pattern[:pattern], centroids)] << pattern
      end

      clusters
    end

    ##
    # Recompute each cluster's centroid as the average pattern of its
    # members; empty clusters keep their previous centroid.
    #
    def update_cluster_centroids(clusters, previous_centroids, pattern_length)
      clusters.map.with_index do |cluster, idx|
        next previous_centroids[idx] if cluster.empty?

        PatternMath.centroid(cluster, pattern_length)
      end
    end

    ##
    # Build one similarity-search candidate at start_idx, or nil if there
    # isn't enough future data to measure what happened next.
    #
    def build_similarity_candidate(start_idx, spec, current_pattern)
      lookback = spec.lookback
      outcome = future_outcome(start_idx, lookback, lookback)
      return nil unless outcome

      historical_pattern = spec.shape(@prices[start_idx, lookback])
      end_idx = start_idx + lookback - 1

      {
        start_index: start_idx,
        end_index: end_idx,
        distance: spec.distance(current_pattern, historical_pattern),
        pattern: historical_pattern,
        pattern_start_price: @prices[start_idx],
        pattern_end_price: @prices[end_idx]
      }.merge(outcome)
    end

    ##
    # What happened over the `periods` after a pattern that ends at
    # start_idx + lookback - 1, or nil when no future data exists there.
    #
    # @return [Hash, nil] :future_return and :future_prices
    #
    def future_outcome(start_idx, lookback, periods)
      future_start = start_idx + lookback
      future_end = [future_start + periods, @prices.size - 1].min
      future_prices = @prices[future_start..future_end]

      return nil if future_prices.nil? || future_prices.empty?

      base_price = @prices[future_start - 1]

      {
        future_return: (future_prices.last - base_price) / base_price,
        future_prices: future_prices
      }
    end

    ##
    # Assemble the forecast hash from the matches, their horizon returns
    # and the current price.
    #
    def build_forecast(similar, future_returns, current_price)
      mean_return = future_returns.sum / future_returns.size.to_f
      spread = 1.96 * PatternMath.standard_deviation(future_returns)
      growth = 1 + mean_return

      {
        forecast_price: current_price * growth,
        forecast_return: mean_return,
        confidence_interval_95: [
          current_price * (growth - spread),
          current_price * (growth + spread)
        ],
        num_matches: similar.size,
        similar_patterns: similar,
        current_price: current_price
      }
    end

    ##
    # Detect double top pattern
    #
    def detect_double_top
      ChartPatterns.double_tops(@prices, find_peaks)
    end

    ##
    # Detect double bottom pattern
    #
    def detect_double_bottom
      ChartPatterns.double_bottoms(@prices, find_valleys)
    end

    ##
    # Detect head and shoulders
    #
    def detect_head_shoulders
      ChartPatterns.head_and_shoulders(find_peaks)
    end

    ##
    # Detect triangle pattern
    #
    def detect_triangle
      # Simplified: look for converging highs and lows
      recent = @prices.last(60)
      return [] if recent.size < 30

      peaks = ChartPatterns.extrema(recent, :>=)
      valleys = ChartPatterns.extrema(recent, :<=)

      return [] if peaks.size < 2 || valleys.size < 2

      ChartPatterns.converging_triangle(peaks, valleys)
    end

    ##
    # Find peaks (local maxima)
    #
    def find_peaks
      ChartPatterns.extrema(@prices, :>=)
    end

    ##
    # Find valleys (local minima)
    #
    def find_valleys
      ChartPatterns.extrema(@prices, :<=)
    end

    ##
    # What a similarity search compares and how: window length, distance
    # metric (:euclidean, :dtw, :correlation) and whether to normalize.
    #
    SearchSpec = ::Data.define(:lookback, :metric, :normalize) do
      # Start indices of every historical window in a series of `size`
      # prices that may be compared with the current pattern. Windows that
      # overlap the current pattern, or leave fewer than 20 periods of
      # future data, are excluded.
      def candidate_starts(size)
        0...(size - lookback - [20, lookback].max)
      end

      # The pattern as compared: normalized to 0-1 when requested
      def shape(pattern)
        normalize ? PatternMath.normalize(pattern) : pattern
      end

      # Distance between two patterns under this spec's metric (lower is closer)
      def distance(pattern_1, pattern_2)
        case metric
        when :dtw then PatternMath.dtw_distance(pattern_1, pattern_2)
        when :correlation then -PatternMath.pearson_correlation(pattern_1, pattern_2) # Negative so lower is better
        else
          # :euclidean and any unrecognized method both fall back to euclidean distance
          PatternMath.euclidean_distance(pattern_1, pattern_2)
        end
      end
    end

    ##
    # Pure numeric helpers: distances, correlation and summary statistics
    #
    module PatternMath
      ##
      # Normalize pattern to 0-1 range
      #
      def self.normalize(pattern)
        min, max = pattern.minmax
        range = max - min

        return pattern if range.zero?

        pattern.map { |p| (p - min) / range }
      end

      ##
      # Euclidean distance between two patterns
      #
      def self.euclidean_distance(pattern_1, pattern_2)
        return Float::INFINITY if pattern_1.size != pattern_2.size

        Math.sqrt(pattern_1.zip(pattern_2).sum { |a, b| (a - b)**2 })
      end

      ##
      # Dynamic Time Warping distance
      #
      # Allows patterns to be stretched in time for better matching. Builds
      # the DTW matrix one row at a time.
      #
      def self.dtw_distance(pattern_1, pattern_2)
        row = [0] + Array.new(pattern_2.size, Float::INFINITY)
        pattern_1.each { |value| row = dtw_row(row, value, pattern_2) }
        row.last
      end

      ##
      # Next DTW matrix row for one value of the first pattern, given the
      # previous row.
      #
      def self.dtw_row(previous_row, value, pattern_2)
        row = [Float::INFINITY]
        pattern_2.each_with_index do |other, col|
          row << ((value - other).abs + [previous_row[col + 1], row[col], previous_row[col]].min)
        end
        row
      end

      ##
      # Pearson correlation coefficient
      #
      def self.pearson_correlation(xs, ys)
        n = xs.size
        return 0.0 if n != ys.size || n < 2

        numerator = cross_product_spread(xs, ys, n)
        denominator = Math.sqrt(sum_of_squares_spread(xs, n) * sum_of_squares_spread(ys, n))

        return 0.0 if denominator.zero?

        numerator / denominator
      end

      ##
      # n * Sum(x*y) - Sum(x) * Sum(y), the covariance term of the Pearson formula
      #
      def self.cross_product_spread(xs, ys, n)
        (n * xs.zip(ys).sum { |a, b| a * b }) - (xs.sum * ys.sum)
      end

      ##
      # n * Sum(v^2) - (Sum v)^2, the variance term of the Pearson formula
      #
      def self.sum_of_squares_spread(values, n)
        (n * values.sum { |a| a**2 }) - (values.sum**2)
      end

      ##
      # Standard deviation
      #
      def self.standard_deviation(values)
        return 0.0 if values.empty?

        count = values.size.to_f
        mean = values.sum / count
        Math.sqrt(values.map { |v| (v - mean)**2 }.sum / count)
      end

      ##
      # Fractional change from the first to the last value
      #
      def self.trend(pattern)
        first = pattern.first.to_f
        (pattern.last.to_f - first) / first
      end

      ##
      # Period-over-period fractional returns
      #
      def self.returns(pattern)
        pattern.each_cons(2).map { |a, b| (b - a).to_f / a }
      end

      ##
      # Index of the centroid closest (euclidean) to the pattern
      #
      def self.nearest_index(pattern, centroids)
        distances = centroids.map { |centroid| euclidean_distance(pattern, centroid) }
        distances.index(distances.min)
      end

      ##
      # Element-wise mean of the cluster members' :pattern over their first
      # pattern_length values
      #
      def self.centroid(cluster, pattern_length)
        count = cluster.size.to_f
        cluster.map { |member| member[:pattern].first(pattern_length) }.transpose.map { |column| column.sum / count }
      end
    end

    ##
    # Chart-pattern recognition over a price series and its extrema
    # (each extremum is a Hash with :index and :price).
    #
    module ChartPatterns
      MAX_GAP = 60          # extrema further apart than this are unrelated
      MAX_HEIGHT_DIFF = 0.05 # twin extrema must be within 5% of each other
      MIN_SWING = 0.03       # the swing between twins must be at least 3%
      WINDOW = 5             # neighbors on each side for local extrema

      ##
      # Every double top formed by consecutive peaks
      #
      def self.double_tops(prices, peaks)
        peaks.each_cons(2).filter_map { |first, second| double_top(prices, first, second) }
      end

      ##
      # Every double bottom formed by consecutive valleys
      #
      def self.double_bottoms(prices, valleys)
        valleys.each_cons(2).filter_map { |first, second| double_bottom(prices, first, second) }
      end

      ##
      # A double-top Hash for two peaks, or nil when they don't form one
      #
      def self.double_top(prices, first, second)
        return unless twins?(first, second)

        first_index, first_price = first.values_at(:index, :price)
        second_index = second[:index]
        valley_low = prices[(first_index + 1)...second_index]&.min
        return if valley_low.nil? # adjacent peaks — no valley between them

        valley_drop = (first_price - valley_low) / first_price
        return if valley_drop < MIN_SWING

        { type: :double_top, peak1_index: first_index, peak2_index: second_index,
          peak_price: (first_price + second[:price]) / 2.0, valley_price: valley_low, strength: valley_drop }
      end

      ##
      # A double-bottom Hash for two valleys, or nil when they don't form one
      #
      def self.double_bottom(prices, first, second)
        return unless twins?(first, second)

        first_index, first_price = first.values_at(:index, :price)
        second_index = second[:index]
        peak_high = prices[(first_index + 1)...second_index]&.max
        return if peak_high.nil? # adjacent valleys — no peak between them

        peak_rise = (peak_high - first_price) / first_price
        return if peak_rise < MIN_SWING

        { type: :double_bottom, valley1_index: first_index, valley2_index: second_index,
          valley_price: (first_price + second[:price]) / 2.0, peak_price: peak_high, strength: peak_rise }
      end

      ##
      # Two extrema close enough in time and similar enough in price
      #
      def self.twins?(first, second)
        first_price = first[:price]
        return false if (second[:index] - first[:index]) > MAX_GAP

        (first_price - second[:price]).abs / first_price <= MAX_HEIGHT_DIFF
      end

      ##
      # Every head-and-shoulders formed by three consecutive peaks
      #
      def self.head_and_shoulders(peaks)
        peaks.each_cons(3).filter_map { |left, head, right| head_and_shoulders_at(left, head, right) }
      end

      ##
      # A head-and-shoulders Hash for three peaks, or nil
      #
      def self.head_and_shoulders_at(left, head, right)
        left_price  = left[:price]
        right_price = right[:price]
        head_price  = head[:price]

        # Head should be higher than shoulders
        return unless head_price > left_price && head_price > right_price
        # Shoulders should be similar height
        return if (left_price - right_price).abs / left_price > MAX_HEIGHT_DIFF

        { type: :head_and_shoulders, left_shoulder: left[:index], head: head[:index],
          right_shoulder: right[:index], neckline: (left_price + right_price) / 2.0 }
      end

      ##
      # The triangle pattern result if peaks are trending down and valleys
      # are trending up (converging), otherwise no patterns.
      #
      def self.converging_triangle(peaks, valleys)
        return [] unless slope(peaks).negative? && slope(valleys).positive?

        [{
          type: :symmetrical_triangle,
          apex: peaks.last[:index]
        }]
      end

      ##
      # Slope of price change between the first and last extrema points
      #
      def self.slope(points)
        first = points.first
        last = points.last
        (last[:price] - first[:price]) / (last[:index] - first[:index])
      end

      ##
      # Local extrema of a series. A point is an extremum when it satisfies
      # `comparator` (:>= for peaks, :<= for valleys) against every price
      # within WINDOW on both sides.
      #
      def self.extrema(series, comparator)
        (WINDOW...(series.size - WINDOW)).filter_map { |idx| extremum_at(series, idx, comparator) }
      end

      ##
      # The extremum Hash at idx, or nil when idx is not an extremum
      #
      def self.extremum_at(series, idx, comparator)
        current = series[idx]
        neighbors = series[(idx - WINDOW)...idx] + series[(idx + 1)..(idx + WINDOW)]
        return unless neighbors.all? { |price| current.send(comparator, price) }

        { index: idx, price: current }
      end
    end
  end
end
