# frozen_string_literal: true

# SQA::MarketRegime - Detect market regimes (bull/bear/sideways)
#
# Market regimes are distinct market conditions that affect trading strategy
# effectiveness. This module identifies regimes based on:
# - Trend direction (bull/bear)
# - Volatility levels (VIX, ATR)
# - Market breadth
# - Momentum indicators
#
# Example:
#   regime = SQA::MarketRegime.detect(stock)
#   # => { type: :bull, volatility: :low, strength: :strong, dates: [...] }

module SQA
  module MarketRegime
    class << self
      # Detect current market regime for a stock
      #
      # @param stock [SQA::Stock] Stock to analyze
      # @param lookback [Integer] Days to look back for regime detection
      # @param window [Integer] Alias for lookback (for backward compatibility)
      # @return [Hash] Regime metadata with both symbolic and numeric values
      #
      def detect(stock, lookback: nil, window: nil)
        period = lookback_period(lookback, window)
        prices = stock.df["adj_close_price"].to_a
        return { type: :unknown } if prices.size < period

        scored_regime(prices.last(period)).merge(lookback_days: period, detected_at: Time.now)
      end

      # Symbolic and numeric trend, volatility and strength classifications
      # of +prices+.
      #
      # @param prices [Array<Float>] Price array
      # @return [Hash] { type:, trend_score:, volatility:, volatility_score:, strength:, strength_score: }
      #
      def scored_regime(prices)
        trend_data = detect_trend_with_score(prices)

        { type: trend_data[:type], trend_score: trend_data[:score] }
          .merge(labeled(:volatility, detect_volatility_with_score(prices)),
                 labeled(:strength, detect_strength_with_score(prices)))
      end

      # A { type:, score: } classification keyed as +name+ and "+name+_score".
      #
      # @param name [Symbol] e.g. :volatility
      # @param data [Hash] { type: Symbol, score: Float }
      # @return [Hash]
      #
      def labeled(name, data)
        { name => data[:type], :"#{name}_score" => data[:score] }
      end

      # Accept both lookback and window for backward compatibility:
      # lookback takes precedence if both are provided; 60 when neither is.
      #
      # @return [Integer]
      #
      def lookback_period(lookback, window)
        [lookback, window, 60].compact.first
      end

      # Detect market regimes across entire history
      #
      # Splits historical data into regime periods
      #
      # @param stock [SQA::Stock] Stock to analyze
      # @param window [Integer] Rolling window for regime detection
      # @return [Array<Hash>] Array of regime periods
      #
      def detect_history(stock, window: 60)
        prices = stock.df["adj_close_price"].to_a
        starts = regime_starts(prices, window)

        starts.each_with_index.map do |(start, type), n|
          regime_period(prices, type, start, starts.dig(n + 1, 0), window)
        end
      end

      # Where each trend regime begins: the trend of every rolling window of
      # window + 1 prices, kept only where it differs from the previous one.
      #
      # @param prices [Array<Float>] Price array
      # @param window [Integer] Rolling window size
      # @return [Array<Array(Integer, Symbol)>] [start_index, regime_type] pairs
      #
      def regime_starts(prices, window)
        (window...prices.size).map { |i| [i, window_trend(prices, i, window)] }
                              .chunk_while { |(_, before), (_, after)| before == after }
                              .map(&:first)
      end

      # Trend of the window + 1 prices ending at index +i+.
      #
      # @return [Symbol]
      #
      def window_trend(prices, i, window)
        detect_trend(prices[(i - window)..i])
      end

      # One regime period running from +start+ up to the next regime's start
      # (or the end of +prices+). Its volatility is that of the rolling window
      # where the next regime begins, or of the remaining prices for the last
      # regime.
      #
      # @param prices [Array<Float>] Price array
      # @param type [Symbol] Regime type
      # @param start [Integer] Index where this regime begins
      # @param next_start [Integer, nil] Index where the next regime begins
      # @param window [Integer] Rolling window size
      # @return [Hash] Regime period
      #
      def regime_period(prices, type, start, next_start, window)
        end_index = (next_start || prices.size) - 1
        volatility_prices = next_start ? prices[(next_start - window)..next_start] : prices[start..]

        {
          type: type,
          start_index: start,
          end_index: end_index,
          duration: end_index - start + 1,
          volatility: detect_volatility(volatility_prices)
        }
      end

      # Classify regime type based on trend with numeric score
      #
      # @param prices [Array<Float>] Price array
      # @return [Hash] { type: Symbol, score: Float }
      #
      def detect_trend_with_score(prices)
        return { type: :unknown, score: 0.0 } if prices.size < 20

        # Simple moving averages. `prices` may be shorter than the nominal
        # 60-day long window (e.g. detect_history's rolling window), so
        # divide by the slice actually taken rather than a fixed 60 --
        # otherwise a short window silently deflates sma_long, biasing
        # every trend toward :bull.
        sma_short = mean(prices.last(20))
        sma_long = mean(prices.last(60))

        # Calculate trend strength (percentage above/below SMA)
        pct_above_sma = percent_above(prices.last, sma_long)

        { type: trend_type(pct_above_sma, sma_short, sma_long), score: pct_above_sma }
      end

      # Bull when price is >5% above the long SMA and the short SMA leads,
      # bear when >5% below and the short SMA trails, sideways otherwise.
      #
      # @param pct_above_sma [Float] Percent of price above the long SMA
      # @param sma_short [Float] Short simple moving average
      # @param sma_long [Float] Long simple moving average
      # @return [Symbol] :bull, :bear, or :sideways
      #
      def trend_type(pct_above_sma, sma_short, sma_long)
        if pct_above_sma > 5 && sma_short > sma_long
          :bull
        elsif pct_above_sma < -5 && sma_short < sma_long
          :bear
        else
          :sideways
        end
      end

      # Percent by which +price+ is above +average+ (negative when below).
      #
      # @return [Float]
      #
      def percent_above(price, average)
        ((price - average) / average * 100.0)
      end

      # Arithmetic mean of +values+.
      #
      # @param values [Array<Numeric>]
      # @return [Float]
      #
      def mean(values)
        values.sum / values.size.to_f
      end

      # Classify regime type based on trend (backward compatibility)
      #
      # @param prices [Array<Float>] Price array
      # @return [Symbol] :bull, :bear, or :sideways
      #
      def detect_trend(prices)
        detect_trend_with_score(prices)[:type]
      end

      # Detect volatility regime with numeric score
      #
      # @param prices [Array<Float>] Price array
      # @return [Hash] { type: Symbol, score: Float }
      #
      def detect_volatility_with_score(prices)
        return { type: :unknown, score: 0.0 } if prices.size < 20

        # Average absolute daily return, in percent
        returns = prices.each_cons(2).map { |prev, curr| percent_above(curr, prev).abs }
        avg_volatility = returns.sum / returns.size

        { type: volatility_type(avg_volatility), score: avg_volatility }
      end

      # @param avg_volatility [Float] Average absolute daily return, in percent
      # @return [Symbol] :low (<1), :medium (<2.5), or :high
      #
      def volatility_type(avg_volatility)
        if avg_volatility < 1.0
          :low
        elsif avg_volatility < 2.5
          :medium
        else
          :high
        end
      end

      # Detect volatility regime (backward compatibility)
      #
      # @param prices [Array<Float>] Price array
      # @return [Symbol] :low, :medium, or :high
      #
      def detect_volatility(prices)
        detect_volatility_with_score(prices)[:type]
      end

      # Detect trend strength with numeric score
      #
      # @param prices [Array<Float>] Price array
      # @return [Hash] { type: Symbol, score: Float }
      #
      def detect_strength_with_score(prices)
        return { type: :unknown, score: 0.0 } if prices.size < 20

        # Look at consistency of direction
        directional_pct = directional_percent(prices)

        { type: strength_type(directional_pct), score: directional_pct }
      end

      # Percent of day-over-day moves in the dominant direction (a flat day
      # counts as down).
      #
      # @param prices [Array<Float>] Price array (at least 2)
      # @return [Float]
      #
      def directional_percent(prices)
        total_days = prices.size - 1
        up_days = up_day_count(prices)
        [up_days, total_days - up_days].max.to_f / total_days * 100
      end

      # Number of day-over-day price increases.
      #
      # @return [Integer]
      #
      def up_day_count(prices)
        prices.each_cons(2).count { |prev, curr| curr > prev }
      end

      # @param directional_pct [Float] Percent of days moving in the dominant direction
      # @return [Symbol] :strong (>70), :moderate (>55), or :weak
      #
      def strength_type(directional_pct)
        if directional_pct > 70
          :strong
        elsif directional_pct > 55
          :moderate
        else
          :weak
        end
      end

      # Detect trend strength (backward compatibility)
      #
      # @param prices [Array<Float>] Price array
      # @return [Symbol] :weak, :moderate, or :strong
      #
      def detect_strength(prices)
        detect_strength_with_score(prices)[:type]
      end

      # Split data by regime
      #
      # @param stock [SQA::Stock] Stock to analyze
      # @return [Hash] Data grouped by regime type
      #
      def split_by_regime(stock)
        regimes = detect_history(stock)
        prices = stock.df["adj_close_price"].to_a

        grouped = { bull: [], bear: [], sideways: [] }
        regimes.each { |regime| grouped[regime[:type]] << regime_slice(prices, regime) }
        grouped
      end

      # A regime period's prices with its index range and duration.
      #
      # @param prices [Array<Float>] Full price array
      # @param regime [Hash] Period from .detect_history
      # @return [Hash] { prices:, start_index:, end_index:, duration: }
      #
      def regime_slice(prices, regime)
        start_index, end_index, duration = regime.values_at(:start_index, :end_index, :duration)
        { prices: prices[start_index..end_index], start_index: start_index, end_index: end_index, duration: duration }
      end
    end
  end
end
