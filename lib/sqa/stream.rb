# frozen_string_literal: true

#
# Real-Time Stock Price Stream Processor
#
# This module provides real-time processing of stock price updates,
# calculating indicators on-the-fly and generating trading signals
# as new market data arrives.
#
# Key Features:
# - Event-driven architecture for live data processing
# - Rolling window of recent prices and indicators
# - On-demand indicator calculation
# - Strategy execution on price updates
# - Thread-safe operations
# - Callback system for signal notifications
#
# Example:
#   stream = SQA::Stream.new(
#     ticker: 'AAPL',
#     window_size: 100,
#     strategies: [SQA::Strategy::RSI, SQA::Strategy::MACD]
#   )
#
#   # Add callback for signals
#   stream.on_signal do |signal, data|
#     puts "Signal: #{signal} at price #{data[:price]}"
#   end
#
#   # Feed live price data
#   stream.update(price: 150.25, volume: 1_000_000, timestamp: Time.now)
#

module SQA
  class Stream
    # Price points required before strategies run; window_size must be at least this.
    MIN_DATA_POINTS = 30

    # One market-data update as handed to #update.
    Bar = Data.define(:price, :volume, :high, :low, :timestamp) do
      # Values appended to each buffer: missing volume is 0, missing
      # high/low fall back to the price.
      def buffer_values
        {
          prices: price.to_f,
          volumes: (volume || 0).to_f,
          highs: (high || price).to_f,
          lows: (low || price).to_f,
          timestamps: timestamp
        }
      end
    end

    # Stateless helpers: strategy execution, vote counting, price range.
    module Support
      module_function

      # One strategy's signal for +vector+: a Class is asked to .trade, a
      # callable is called, anything else (or a failure) holds.
      def run_strategy(strategy, vector)
        if strategy.is_a?(Class)
          strategy.trade(vector)
        elsif strategy.respond_to?(:call)
          strategy.call(vector)
        else
          :hold
        end
      rescue => e
        puts "Warning: Strategy #{strategy} failed: #{e.message}"
        :hold
      end

      # Determine consensus signal from multiple strategy outputs
      def consensus_signal(signals)
        votes = signals.tally
        buy_votes = votes[:buy] || 0
        sell_votes = votes[:sell] || 0
        hold_votes = votes[:hold] || 0

        # Majority wins
        if buy_votes > sell_votes && buy_votes > hold_votes
          :buy
        elsif sell_votes > buy_votes && sell_votes > hold_votes
          :sell
        else
          :hold
        end
      end

      # Min, max and range of +prices+ (nil when empty)
      def price_range(prices)
        return nil if prices.empty?

        min, max = prices.minmax
        { min: min, max: max, range: max - min }
      end
    end

    # Latest emitted signal and number of updates received.
    Status = Struct.new(:last_signal, :update_count)

    # Indicators computed from high, low and close; all others take prices only.
    HLC_INDICATORS = %i[stoch adx atr].freeze

    # Built-in indicators; any other name must be an SQAI method.
    PRICE_INDICATORS = %i[rsi sma ema macd bbands].freeze

    # A point-in-time copy of the price buffers that computes indicators.
    Series = Data.define(:prices, :volumes, :highs, :lows) do
      # Calculate technical indicator +name+ via SQAI.
      # @raise [RuntimeError] for a name SQAI does not provide
      def calculate(name, **)
        return SQAI.public_send(name, highs, lows, prices, **) if HLC_INDICATORS.include?(name)
        raise "Unknown indicator: #{name}" unless PRICE_INDICATORS.include?(name) || SQAI.respond_to?(name)

        SQAI.public_send(name, prices, **)
      end
    end

    attr_reader :ticker, :window_size, :strategies, :data_buffer, :indicator_cache

    def initialize(ticker:, window_size: 100, strategies: [])
      @ticker = ticker
      @window_size = self.class.validated_window_size(window_size)
      @strategies = Array(strategies)
      @callbacks = { signal: [], update: [] }

      # Thread-safe data structures
      @mutex = Mutex.new
      @data_buffer = { prices: [], volumes: [], highs: [], lows: [], timestamps: [] }

      @indicator_cache = {}
      @status = Status.new(:hold, 0)
    end

    # @return [Integer] +window_size+ when it holds at least MIN_DATA_POINTS
    # @raise [ArgumentError] when it is smaller
    def self.validated_window_size(window_size)
      return window_size if window_size >= MIN_DATA_POINTS

      raise ArgumentError, "window_size must be at least #{MIN_DATA_POINTS} (got #{window_size})"
    end

    # Add a strategy to the stream processor
    def add_strategy(strategy)
      @mutex.synchronize do
        @strategies << strategy
      end
      self
    end

    # Register callback for trading signals
    #
    # Example:
    #   stream.on_signal do |signal, data|
    #     puts "#{signal.upcase} at $#{data[:price]}"
    #   end
    def on_signal(&block)
      @callbacks[:signal] << block
      self
    end

    # Register callback for price updates
    #
    # Example:
    #   stream.on_update do |data|
    #     puts "Price updated: $#{data[:price]}"
    #   end
    def on_update(&block)
      @callbacks[:update] << block
      self
    end

    # Update stream with new market data
    #
    # Required fields: price
    # Optional fields: volume, high, low, timestamp
    def update(price:, volume: nil, high: nil, low: nil, timestamp: Time.now)
      bar = Bar.new(price:, volume:, high:, low:, timestamp:)
      @mutex.synchronize { append_bar(bar) }

      # Notify update callbacks
      update_data = bar.to_h.merge(count: @status.update_count)
      @callbacks[:update].each { |callback| callback.call(update_data) }

      # Process strategies if we have enough data
      process_strategies if sufficient_data?

      nil
    end

    # Get current price
    def current_price
      @mutex.synchronize { @data_buffer[:prices].last }
    end

    # Get recent prices
    def recent_prices(count = nil)
      @mutex.synchronize do
        count ? @data_buffer[:prices].last(count) : @data_buffer[:prices].dup
      end
    end

    # Get recent volumes
    def recent_volumes(count = nil)
      @mutex.synchronize do
        count ? @data_buffer[:volumes].last(count) : @data_buffer[:volumes].dup
      end
    end

    # Calculate or retrieve cached indicator
    #
    # Example:
    #   rsi = stream.indicator(:rsi, period: 14)
    #   sma = stream.indicator(:sma, period: 20)
    def indicator(name, **options)
      cache_key = [name, options].hash

      @mutex.synchronize do
        @indicator_cache.fetch(cache_key) { @indicator_cache[cache_key] = snapshot.calculate(name, **options) }
      end
    end

    # Get current trading signal from last strategy execution
    def current_signal
      @status.last_signal
    end

    # Get statistics about the stream
    def stats
      @mutex.synchronize do
        prices = @data_buffer[:prices]
        {
          ticker: @ticker,
          updates: @status.update_count,
          buffer_size: prices.size,
          window_size: @window_size,
          current_price: prices.last,
          price_range: Support.price_range(prices),
          last_signal: @status.last_signal,
          strategies: @strategies.size,
          callbacks: @callbacks[:signal].size
        }
      end
    end

    # Reset the stream (clear all data)
    def reset
      @mutex.synchronize do
        @data_buffer.each_value(&:clear)
        @indicator_cache.clear
        @status = Status.new(:hold, 0)
      end
      self
    end

    private

    # Check if we have enough data to run strategies
    def sufficient_data?
      @data_buffer[:prices].size >= MIN_DATA_POINTS
    end

    # Append one bar to the buffers, trim them to the window and invalidate
    # the indicator cache (recalculated on demand). Caller holds @mutex.
    def append_bar(bar)
      bar.buffer_values.each { |buffer, value| @data_buffer[buffer] << value }
      trim_buffers
      @indicator_cache.clear
      @status.update_count += 1
    end

    # Copy of the price/volume/high/low buffers.
    def snapshot
      Series.new(*@data_buffer.values_at(:prices, :volumes, :highs, :lows).map(&:dup))
    end

    # Trim buffers to maintain window size
    def trim_buffers
      @data_buffer.each_value do |buffer|
        buffer.shift while buffer.size > @window_size
      end
    end

    # Process all strategies with current data
    def process_strategies
      return if @strategies.empty?

      # Build vector with current market data and indicators
      vector = build_vector

      signals = @strategies.map { |strategy| Support.run_strategy(strategy, vector) }
      signal  = Support.consensus_signal(signals)

      # Only emit if signal changed
      emit_signal(signal, signals.tally) unless signal == @status.last_signal
    end

    # Record +signal+ as the latest and notify the signal callbacks.
    def emit_signal(signal, strategies_vote)
      @status.last_signal = signal

      signal_data = {
        signal: signal,
        price: current_price,
        timestamp: @data_buffer[:timestamps].last,
        strategies_vote: strategies_vote
      }

      @callbacks[:signal].each { |callback| callback.call(signal, signal_data) }
    end

    # Build data vector for strategy execution
    def build_vector
      require 'ostruct'

      series = snapshot
      prices = series.prices

      OpenStruct.new(
        ticker: @ticker, prices: prices, volumes: series.volumes, highs: series.highs, lows: series.lows,
        current_price: prices.last, **indicator_values(series)
      )
    end

    # Common indicators for the strategy vector (nil when one cannot be computed).
    def indicator_values(series)
      {
        rsi: lazy_indicator(series, :rsi, period: 14),
        sma: lazy_indicator(series, :sma, period: 20),
        ema: lazy_indicator(series, :ema, period: 20),
        macd: lazy_indicator(series, :macd),
        stoch_k: lazy_indicator(series, :stoch, &:first),
        stoch_d: lazy_indicator(series, :stoch, &:last),
        bb_upper: lazy_indicator(series, :bbands, &:first),
        bb_middle: lazy_indicator(series, :bbands) { |r| r[1] },
        bb_lower: lazy_indicator(series, :bbands) { |r| r[2] }
      }
    end

    # Indicator +name+ from +series+, passed through +extractor+ when given;
    # nil if the calculation fails.
    def lazy_indicator(series, name, **, &extractor)
      result = series.calculate(name, **)
      extractor ? extractor.call(result) : result
    rescue
      nil
    end
  end
end
