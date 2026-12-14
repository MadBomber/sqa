# frozen_string_literal: true

#
# Strategy Generator - Reverse Engineering Profitable Trades
#
# This module analyzes historical price data to identify inflection points (turning points)
# that precede significant price movements. It discovers which indicator patterns were
# present at those inflection points.
#
# FPOP (Future Period of Performance): The number of days to look ahead from an
# inflection point to measure if the price change exceeds the threshold.
#
# Process:
# 1. Detect inflection points (local minima for buys, local maxima for sells)
# 2. Check if price change during fpop period exceeds threshold percentage
# 3. Calculate all indicators at those profitable inflection points
# 4. Identify which indicators were "active" (in buy/sell zones)
# 5. Find common patterns across profitable trades
# 6. Generate trading rules from discovered patterns
# 7. Optionally create KBS rules or strategy classes
#
# Example:
#   generator = SQA::StrategyGenerator.new(
#     stock: stock,
#     min_gain_percent: 10.0,
#     fpop: 10  # Future Period of Performance (days)
#   )
#
#   patterns = generator.discover_patterns
#   strategy = generator.generate_strategy
#

module SQA
  class StrategyGenerator
    # Represents a profitable trade opportunity discovered in historical data
    class ProfitablePoint
      attr_accessor :entry_index, :entry_price, :exit_index, :exit_price,
                    :gain_percent, :holding_days, :indicators,
                    :fpl_min_delta, :fpl_max_delta, :fpl_risk, :fpl_direction, :fpl_magnitude

      def initialize(entry_index:, entry_price:, exit_index:, exit_price:, fpl_data: nil)
        @entry_index = entry_index
        @entry_price = entry_price
        @exit_index = exit_index
        @exit_price = exit_price
        @gain_percent = ((exit_price - entry_price) / entry_price * 100.0)
        @holding_days = exit_index - entry_index
        @indicators = {}

        assign_fpl(fpl_data) if fpl_data
      end

      def to_s
        fpl_info = fpl_direction ? " dir=#{fpl_direction} risk=#{fpl_risk.round(2)}%" : ""
        "ProfitablePoint(gain=#{gain_percent.round(2)}%, days=#{holding_days}, entry=#{entry_index}#{fpl_info})"
      end

      private

      # FPL quality metrics
      def assign_fpl(fpl_data)
        @fpl_min_delta = fpl_data[:min_delta]
        @fpl_max_delta = fpl_data[:max_delta]
        @fpl_risk = fpl_data[:risk]
        @fpl_direction = fpl_data[:direction]
        @fpl_magnitude = fpl_data[:magnitude]
      end
    end

    # Represents a discovered indicator pattern
    class Pattern
      attr_accessor :conditions, :frequency, :avg_gain, :avg_holding_days,
                    :success_rate, :occurrences,
                    :context

      def initialize(conditions: {})
        @conditions = conditions
        @frequency = 0
        @avg_gain = 0.0
        @avg_holding_days = 0.0
        @success_rate = 0.0
        @occurrences = []
        @context = PatternContext.new
      end

      def to_s
        ctx_info = @context.valid? ? " [#{@context.summary}]" : ""
        "Pattern(conditions=#{conditions.size}, freq=#{frequency}, gain=#{avg_gain.round(2)}%, " \
          "success=#{success_rate.round(2)}%#{ctx_info})"
      end

      # Average gain and holding period over the occurrences, and the
      # success rate against all profitable points.
      #
      # Simplified: the success rate uses frequency as a proxy; in
      # production you'd backtest the pattern.
      def update_statistics(total_points)
        @avg_gain = mean(occurrences.map(&:gain_percent))
        @avg_holding_days = mean(occurrences.map(&:holding_days))
        @success_rate = (frequency.to_f / total_points * 100.0)
      end

      # Multi-line console report for this pattern, numbered from 1
      def report(number)
        lines = [
          "",
          "Pattern ##{number}:",
          "  Frequency: #{frequency} occurrences",
          "  Average Gain: #{avg_gain.round(2)}%",
          "  Average Holding: #{avg_holding_days.round(1)} days",
          "  Success Rate: #{success_rate.round(2)}%",
          "  Conditions:"
        ]
        lines.concat(conditions.map { |indicator, state| "    - #{indicator}: #{state}" })
        lines.join("\n")
      end

      # One CSV row for this pattern, numbered from 1
      def csv_row(number)
        [
          number,
          frequency,
          avg_gain.round(2),
          avg_holding_days.round(1),
          success_rate.round(2),
          conditions.map { |k, v| "#{k}=#{v}" }.join('; ')
        ]
      end

      private

      def mean(values)
        values.sum / values.size.to_f
      end
    end

    # Pattern Context - metadata about when/where pattern is valid
    class PatternContext
      attr_accessor :market_regime, :valid_months, :valid_quarters,
                    :discovered_period, :validation_period,
                    :stability_score, :sector, :volatility_regime

      def initialize
        @market_regime = nil        # :bull, :bear, :sideways
        @valid_months = []          # [10, 11, 12, 1] for Q4/Q1
        @valid_quarters = []        # [1, 4] for Q1/Q4
        @discovered_period = nil    # "2020-01-01 to 2022-12-31"
        @validation_period = nil    # "2023-01-01 to 2024-11-08"
        @stability_score = nil      # 0.0-1.0, how consistent over time
        @sector = nil               # :technology, :finance, etc.
        @volatility_regime = nil    # :low, :medium, :high
      end

      def valid?
        @market_regime || @valid_months.any? || @sector
      end

      def summary
        parts = []
        parts << @market_regime.to_s if @market_regime
        parts << "months:#{@valid_months.join(',')}" if @valid_months.any?
        parts << "Q#{@valid_quarters.join(',')}" if @valid_quarters.any?
        parts << @sector.to_s if @sector
        parts.join(' ')
      end

      # Check if pattern is valid for given date and conditions
      def valid_for?(date: nil, regime: nil, sector: nil)
        return false if mismatch?(@market_regime, regime)
        return false if mismatch?(@sector, sector)

        calendar_allows?(date)
      end

      # Copy market regime and volatility from SQA::MarketRegime.detect output
      def apply_regime(regime_data)
        @market_regime = regime_data[:type]
        @volatility_regime = regime_data[:volatility]
      end

      # Copy best months/quarters from SQA::SeasonalAnalyzer.analyze output
      def apply_seasonality(seasonal_data)
        @valid_months = seasonal_data[:best_months]
        @valid_quarters = seasonal_data[:best_quarters]
      end

      private

      # Both values given and different
      def mismatch?(own, given)
        own && given && own != given
      end

      # True unless the date falls outside the valid months or quarters
      def calendar_allows?(date)
        return true unless date

        month = date.month
        quarter = ((month - 1) / 3) + 1
        allowed?(@valid_months, month) && allowed?(@valid_quarters, quarter)
      end

      # An empty constraint list allows everything
      def allowed?(constraint, value)
        constraint.empty? || constraint.include?(value)
      end
    end

    # Discovery settings: the gain/loss thresholds that decide whether an
    # inflection point was profitable, the FPOP horizon, the inflection
    # window and the optional FPL quality filters.
    # loss_threshold is the caller's min_loss_percent, possibly nil.
    Settings = ::Data.define(:min_gain_percent, :loss_threshold, :fpop, :inflection_window,
                             :max_fpl_risk, :required_fpl_directions) do
      # Loss threshold, symmetric with the gain threshold unless given
      def min_loss_percent
        loss_threshold || -min_gain_percent
      end

      # Optional: Filter by FPL risk (volatility)
      def risk_exceeded?(fpl_data)
        max_fpl_risk && fpl_data[:risk] > max_fpl_risk
      end

      # Optional: Filter by FPL direction
      def direction_rejected?(fpl_data)
        required_fpl_directions && !required_fpl_directions.include?(fpl_data[:direction])
      end

      def gain?(percent)
        percent >= min_gain_percent
      end

      def loss?(percent)
        percent <= min_loss_percent
      end

      # Settings a walk-forward training-window generator inherits
      # (the loss threshold reverts to symmetric)
      def training_settings
        to_h.except(:loss_threshold)
      end
    end

    # Local minima and maxima of a price series
    module InflectionPoints
      # Indices whose price is <= (minimum) or >= (maximum) every price
      # within `window` on both sides
      def self.detect(prices, window)
        (window...(prices.size - window)).select { |idx| inflection?(prices, idx, window) }
      end

      def self.inflection?(prices, idx, window)
        current = prices[idx]
        neighbors = prices[(idx - window)...idx] + prices[(idx + 1)..(idx + window)]
        neighbors.all? { |p| current <= p } || neighbors.all? { |p| current >= p }
      end
    end

    # Scans inflection points, applies the FPL filters and collects a
    # ProfitablePoint for each one that clears the gain/loss threshold.
    class ProfitScanner
      attr_reader :points, :filter_counts

      def initialize(prices, fpl_analysis, settings)
        @prices = prices
        @fpl_analysis = fpl_analysis
        @settings = settings
        @points = []
        @filter_counts = { risk: 0, direction: 0 }
      end

      def scan(inflection_points)
        inflection_points.each { |idx| scan_point(idx) }
        self
      end

      def self.percent_change(from, to)
        ((to - from) / from * 100.0)
      end

      # Average FPL risk/magnitude and direction distribution of the points,
      # or nil when they carry no FPL data
      def self.fpl_quality_report(points)
        return unless points.any? && points.first.fpl_direction

        [
          "  Average FPL risk: #{average(points.map(&:fpl_risk))}%",
          "  Average FPL magnitude: #{average(points.map(&:fpl_magnitude))}%",
          "  Direction distribution: #{points.map(&:fpl_direction).compact.tally}"
        ].join("\n")
      end

      # Sum of the non-nil values over all values (nil included), rounded
      # to 2 places
      def self.average(values)
        (values.compact.sum / values.size).round(2)
      end

      private

      def scan_point(idx)
        return unless analyzable?(idx)

        fpl_data = @fpl_analysis[idx]
        return if filtered?(fpl_data)

        record(idx, fpl_data)
      end

      # Enough future data and FPL data exist for this index
      def analyzable?(idx)
        idx + @settings.fpop < @prices.size && idx < @fpl_analysis.size
      end

      # Count and report a point rejected by the risk or direction filter
      def filtered?(fpl_data)
        reason = filter_reason(fpl_data)
        return false unless reason

        @filter_counts[reason] += 1
        true
      end

      def filter_reason(fpl_data)
        return :risk if @settings.risk_exceeded?(fpl_data)

        :direction if @settings.direction_rejected?(fpl_data)
      end

      def record(idx, fpl_data)
        entry_price = @prices[idx]
        future_prices = @prices[(idx + 1)..(idx + @settings.fpop)]
        exit_price = exit_price_for(entry_price, future_prices)
        return unless exit_price

        @points << ProfitablePoint.new(
          entry_index: idx,
          entry_price: entry_price,
          exit_index: idx + 1 + future_prices.index(exit_price),
          exit_price: exit_price,
          fpl_data: fpl_data
        )
      end

      # The future high when the gain threshold is cleared, else the future
      # low when the loss threshold is cleared, else nil
      def exit_price_for(entry_price, future_prices)
        low, high = future_prices.minmax
        return high if @settings.gain?(self.class.percent_change(entry_price, high))

        low if @settings.loss?(self.class.percent_change(entry_price, low))
      end
    end

    # Pre-calculates every indicator series used for state extraction
    module IndicatorCache
      def self.build(config, prices, highs, lows)
        {}.merge(
          rsi(prices, config[:rsi]),
          macd(prices, config[:macd]),
          stoch(highs, lows, prices, config[:stoch]),
          smas(prices, config[:sma_cross]),
          ema(prices, config[:ema]),
          bbands(prices, config[:bbands])
        )
      end

      def self.rsi(prices, rsi_config)
        { rsi: SQAI.rsi(prices, period: rsi_config[:period]) }
      end

      def self.macd(prices, macd_config)
        macd_line, signal_line, histogram = SQAI.macd(
          prices,
          fast_period: macd_config[:fast],
          slow_period: macd_config[:slow],
          signal_period: macd_config[:signal]
        )
        { macd_line: macd_line, macd_signal: signal_line, macd_histogram: histogram }
      end

      def self.stoch(highs, lows, prices, stoch_config)
        d_period = stoch_config[:d_period]
        stoch_k, stoch_d = SQAI.stoch(
          highs, lows, prices,
          fastk_period: stoch_config[:k_period],
          slowk_period: d_period,
          slowd_period: d_period
        )
        { stoch_k: stoch_k, stoch_d: stoch_d }
      end

      def self.smas(prices, sma_config)
        {
          sma_short: SQAI.sma(prices, period: sma_config[:short]),
          sma_long: SQAI.sma(prices, period: sma_config[:long])
        }
      end

      def self.ema(prices, ema_config)
        { ema: SQAI.ema(prices, period: ema_config[:period]) }
      end

      def self.bbands(prices, bb_config)
        nbdev = bb_config[:nbdev]
        upper, middle, lower = SQAI.bbands(prices, period: bb_config[:period], nbdev_up: nbdev, nbdev_down: nbdev)
        { bb_upper: upper, bb_middle: middle, bb_lower: lower }
      end
    end

    # Classifies indicator values into discrete states. TA-Lib pads the
    # warmup period (and out-of-range indices) with nil; an indicator with
    # a nil value contributes no state.
    module IndicatorStates
      # All indicator states at idx. series holds :prices and :volumes.
      def self.at(idx, cache, series, config)
        oscillator_states(idx, cache, config).merge(price_states(idx, cache, series, config))
      end

      # RSI, MACD and stochastic states at idx
      def self.oscillator_states(idx, cache, config)
        {}.merge(
          rsi(cache[:rsi], idx, config[:rsi]),
          macd(cache[:macd_line], cache[:macd_signal], idx),
          stoch(cache[:stoch_k], idx, config[:stoch])
        )
      end

      # SMA cross, Bollinger, EMA and volume states at idx
      def self.price_states(idx, cache, series, config)
        price = series[:prices][idx]

        {}.merge(
          sma_cross(cache[:sma_short], cache[:sma_long], idx),
          bb_position(cache, idx, price),
          price_vs_ema(cache[:ema], idx, price),
          volume(series[:volumes], idx, config[:volume])
        )
      end

      # :oversold / :overbought / :neutral against the config's thresholds
      def self.zone(value, zone_config)
        return :oversold if value < zone_config[:oversold]
        return :overbought if value > zone_config[:overbought]

        :neutral
      end

      # :bullish / :bearish when MACD crosses its signal line, else :none
      def self.crossover(macd_prev, signal_prev, macd_curr, signal_curr)
        return :bullish if macd_prev <= signal_prev && macd_curr > signal_curr
        return :bearish if macd_prev >= signal_prev && macd_curr < signal_curr

        :none
      end

      def self.rsi(rsi_series, idx, rsi_config)
        rsi_val = rsi_series&.[](idx)
        return {} if rsi_val.nil?

        { rsi: zone(rsi_val, rsi_config), rsi_value: rsi_val }
      end

      def self.macd(macd_line, macd_signal, idx)
        return {} unless macd_line && macd_signal && idx >= 1

        macd_prev, macd_curr = macd_line.values_at(idx - 1, idx)
        signal_prev, signal_curr = macd_signal.values_at(idx - 1, idx)
        return {} if [macd_prev, macd_curr, signal_prev, signal_curr].include?(nil)

        {
          macd_crossover: crossover(macd_prev, signal_prev, macd_curr, signal_curr),
          macd_position: macd_curr > signal_curr ? :above : :below
        }
      end

      def self.stoch(stoch_k_series, idx, stoch_config)
        stoch_k_val = stoch_k_series&.[](idx)
        return {} if stoch_k_val.nil?

        { stoch: zone(stoch_k_val, stoch_config) }
      end

      def self.sma_cross(short_series, long_series, idx)
        return {} unless short_series && long_series

        sma_short = short_series[idx]
        sma_long = long_series[idx]
        return {} if sma_short.nil? || sma_long.nil?

        { sma_cross: sma_short > sma_long ? :golden : :death }
      end

      def self.bb_position(cache, idx, price)
        upper = cache[:bb_upper]&.[](idx)
        lower = cache[:bb_lower]&.[](idx)
        return {} if price.nil? || upper.nil? || lower.nil?

        { bb_position: band_position(price, upper, lower) }
      end

      def self.band_position(price, upper, lower)
        return :below_lower if price < lower
        return :above_upper if price > upper

        :inside
      end

      def self.price_vs_ema(ema_series, idx, price)
        ema = ema_series&.[](idx)
        return {} if price.nil? || ema.nil?

        { price_vs_ema: price > ema ? :above : :below }
      end

      def self.volume(volumes, idx, vol_config)
        return {} unless idx >= 20 && volumes.size > idx

        avg_volume = volumes[(idx - 19)..idx].sum / 20.0
        { volume: volume_level(volumes[idx], avg_volume, vol_config[:threshold]) }
      end

      def self.volume_level(current_volume, avg_volume, threshold)
        return :high if current_volume > avg_volume * threshold
        return :low if current_volume < avg_volume * 0.5

        :normal
      end

      # Zone of the latest value of a live vector attribute (:rsi, :stoch_k)
      def self.vector_zone(vector, attribute, zone_config)
        raw = vector.respond_to?(attribute) && vector.public_send(attribute)
        return :neutral unless raw

        zone(Array(raw).last, zone_config)
      end

      # MACD crossover state of a live vector's [macd_line, signal_line]
      def self.vector_crossover(vector)
        macd = vector.respond_to?(:macd) && vector.macd
        return :none unless macd

        macd_line, signal_line = macd
        return :none if macd_line.size < 2 || signal_line.size < 2

        crossover(macd_line[-2], signal_line[-2], macd_line.last, signal_line.last)
      end
    end

    # Mines single-, two- and three-indicator patterns from profitable points
    module PatternMiner
      def self.mine(points, min_frequency)
        pattern_map = Hash.new { |h, k| h[k] = Pattern.new(conditions: k) }
        points.each { |point| record(pattern_map, point) }

        patterns = pattern_map.values.select { |p| p.frequency >= min_frequency }
        patterns.sort_by! { |p| [-p.frequency, -p.conditions.size] }
      end

      # Increment frequency and track the occurrence for every combination
      def self.record(pattern_map, point)
        combinations(point.indicators).each do |key|
          pattern = pattern_map[key]
          pattern.frequency += 1
          pattern.occurrences << point
        end
      end

      # Every 1-, 2- and 3-entry sub-hash of the indicator states
      def self.combinations(indicators)
        pairs = indicators.to_a
        (1..3).flat_map { |size| pairs.combination(size).map(&:to_h) }
      end
    end

    # Builds executable strategies (Proc, Class or KBS) from a pattern
    class StrategyBuilder
      # Indicator name => private method reading its state from a vector
      STATE_READERS = {
        rsi: :rsi_state,
        macd_crossover: :macd_crossover_state,
        stoch: :stoch_state
      }.freeze

      def initialize(indicators_config)
        @indicators_config = indicators_config
      end

      def build(pattern, strategy_type)
        case strategy_type
        when :proc then proc_strategy(pattern)
        when :class then class_strategy(pattern)
        when :kbs then kbs_strategy(pattern)
        else
          raise "Unknown strategy type: #{strategy_type}"
        end
      end

      # True when every condition's expected state matches the vector
      def matches?(conditions, vector)
        conditions.reject { |indicator, expected_state| indicator_state(vector, indicator) == expected_state }.empty?
      end

      # Current state of one indicator in a vector, :unknown if unsupported
      def indicator_state(vector, indicator)
        reader = STATE_READERS[indicator]
        reader ? send(reader, vector) : :unknown
      end

      # Anonymous strategy class whose .trade is the given lambda and whose
      # .pattern returns the conditions
      def self.strategy_class(trade, conditions)
        strategy = Class.new
        strategy.define_singleton_method(:trade, &trade)
        strategy.define_singleton_method(:pattern) { conditions }
        strategy
      end

      private

      def rsi_state(vector)
        IndicatorStates.vector_zone(vector, :rsi, @indicators_config[:rsi])
      end

      def stoch_state(vector)
        IndicatorStates.vector_zone(vector, :stoch_k, @indicators_config[:stoch])
      end

      def macd_crossover_state(vector)
        IndicatorStates.vector_crossover(vector)
      end

      # Generate a Proc-based strategy
      def proc_strategy(pattern)
        trade_lambda(pattern.conditions.dup)
      end

      # Generate a Class-based strategy
      def class_strategy(pattern)
        conditions = pattern.conditions.dup
        self.class.strategy_class(trade_lambda(conditions), conditions)
      end

      # :buy when all conditions match the vector, else :hold. Calls go
      # through an explicit receiver because the class strategy installs
      # this lambda with define_singleton_method, which rebinds self.
      def trade_lambda(conditions)
        builder = self
        ->(vector) { builder.matches?(conditions, vector) ? :buy : :hold }
      end

      # Generate a KBS-based strategy
      def kbs_strategy(pattern)
        require_relative 'strategy/kbs_strategy'

        strategy = SQA::Strategy::KBS.new(load_defaults: false)

        # Build rule from pattern
        strategy.add_rule :discovered_pattern do
          pattern.conditions.each do |indicator, state|
            on indicator, { state: state }
          end

          perform do
            assert(:signal, {
              action: :buy,
              confidence: :high,
              reason: :discovered_pattern
            })
          end
        end

        strategy
      end
    end

    # Walk-forward validation: discover on a rolling training window, then
    # backtest each discovered pattern on the following test window.
    class WalkForward
      # Train/test index boundaries (end exclusive) for one iteration
      Window = ::Data.define(:train_start, :train_end, :test_start, :test_end) do
        def self.at(start_idx, train_size, test_size)
          train_end = start_idx + train_size
          new(train_start: start_idx, train_end: train_end, test_start: train_end, test_end: train_end + test_size)
        end

        def train_bounds
          [train_start, train_end]
        end

        def test_bounds
          [test_start, test_end]
        end
      end

      # Window sizes and the step between consecutive windows, in days
      Plan = ::Data.define(:train_size, :test_size, :step_size) do
        # Every window that fits inside `total` prices
        def windows(total)
          0.step(by: step_size)
           .take_while { |start_idx| start_idx + train_size + test_size < total }
           .map { |start_idx| Window.at(start_idx, train_size, test_size) }
        end
      end

      def initialize(stock:, settings:, train_size:, test_size:, step_size:)
        @stock = stock
        @settings = settings
        @plan = Plan.new(train_size: train_size, test_size: test_size, step_size: step_size)
        @dates = []
        @validated_patterns = []
        @validation_results = []
        @iteration = 0
      end

      def run
        print_header
        total = @stock.df["adj_close_price"].to_a.size
        @dates = StrategyGenerator.dates_of(@stock).map { |d| Date.parse(d.to_s) }

        @plan.windows(total).each { |window| run_iteration(window) }

        print_summary
        { validated_patterns: @validated_patterns, validation_results: @validation_results, total_iterations: @iteration }
      end

      # Backtest metrics recorded for each validated pattern
      def self.metrics(results)
        {
          test_return: results.total_return,
          test_sharpe: results.sharpe_ratio,
          test_max_drawdown: results.max_drawdown
        }
      end

      # A pattern is kept when it made money with a decent Sharpe ratio
      def self.validated?(results)
        results.total_return.positive? && results.sharpe_ratio > 0.5
      end

      private

      def run_iteration(window)
        @iteration += 1
        print_iteration(window)

        generator = SQA::StrategyGenerator.new(stock: stock_subset(*window.train_bounds), **@settings)
        train_patterns = generator.discover_patterns(min_pattern_frequency: 2)
        test_data = stock_subset(*window.test_bounds)

        train_patterns.each_index { |index| validate(generator, index, test_data, window) }
      end

      # Backtest one discovered pattern on the out-of-sample test window
      # and record the result.
      def validate(generator, index, test_data, window)
        strategy = generator.generate_strategy(pattern_index: index, strategy_type: :proc)
        results = SQA::Backtest.new(stock: test_data, strategy: strategy).run
        record(generator.patterns[index], results, window)
      rescue => e
        puts "    Warning: Pattern validation failed: #{e.message}"
      end

      def record(pattern, results, window)
        @validation_results << {
          iteration: @iteration,
          pattern: pattern,
          train_period: period_label(*window.train_bounds),
          test_period: period_label(*window.test_bounds),
          **self.class.metrics(results)
        }
        @validated_patterns << pattern if self.class.validated?(results)
      end

      # "first to last" dates of an end-exclusive index range
      def period_label(first, last)
        "#{@dates[first]} to #{@dates[last - 1]}"
      end

      # Stock object holding the [start_idx, end_idx) slice of every column
      def stock_subset(start_idx, end_idx)
        df = @stock.df
        subset = df.columns.to_h { |col| [col, df[col].to_a[start_idx...end_idx]] }

        # Stock#ticker delegates to @data (see def_delegators in stock.rb),
        # so @data must be set here, not a raw @ticker ivar.
        temp_stock = SQA::Stock.allocate
        temp_stock.instance_variable_set(:@data, SQA::DataFrame::Data.new(ticker: @stock.ticker, source: @stock.source))
        temp_stock.instance_variable_set(:@df, SQA::DataFrame.new(subset))
        temp_stock
      end

      def print_header
        puts <<~HEADER

          #{RULE}
          Walk-Forward Validation
          #{RULE}
          Training window: #{@plan.train_size} days
          Testing window: #{@plan.test_size} days
          Step size: #{@plan.step_size} days

        HEADER
      end

      def print_iteration(window)
        puts <<~ITERATION

          Iteration #{@iteration}:
            Train: #{period_label(*window.train_bounds)}
            Test:  #{period_label(*window.test_bounds)}
        ITERATION
      end

      def print_summary
        puts <<~SUMMARY

          #{RULE}
          Validation Complete
            Total iterations: #{@iteration}
            Total patterns tested: #{@validation_results.size}
            Patterns validated: #{@validated_patterns.size}
          #{RULE}
        SUMMARY
      end
    end

    # Detects market regime and seasonality for a stock and tags patterns
    # with that context (plus sector and discovery period).
    class ContextAnalysis
      def initialize(stock, regime:, seasonal:, sector:)
        @stock = stock
        @analyze_regime = regime
        @analyze_seasonal = seasonal
        @sector = sector
        @regime_data = nil
        @seasonal_data = nil
      end

      def analyze
        @regime_data = detect_regime if @analyze_regime
        @seasonal_data = detect_seasonality if @analyze_seasonal
        self
      end

      def tag_all(patterns)
        return if patterns.empty?

        dates = StrategyGenerator.dates_of(@stock)
        period = "#{dates.first} to #{dates.last}"
        patterns.each { |pattern| tag(pattern.context, period) }
      end

      def self.total_days(periods)
        periods.sum { |p| p[:duration] }
      end

      # Console summary of a context-aware discovery run
      def self.summary(patterns)
        <<~SUMMARY

          #{RULE}
          Context-Aware Discovery Complete
            Patterns found: #{patterns.size}
            Patterns with context: #{patterns.count { |p| p.context.valid? }}
          #{RULE}
        SUMMARY
      end

      # Console report of SQA::SeasonalAnalyzer.analyze output
      def self.seasonal_report(seasonal_data)
        <<~SEASONAL

          Seasonal analysis:
            Best months: #{seasonal_data[:best_months].join(', ')}
            Worst months: #{seasonal_data[:worst_months].join(', ')}
            Best quarters: Q#{seasonal_data[:best_quarters].join(', Q')}
            Has seasonal pattern: #{seasonal_data[:has_seasonal_pattern]}
        SEASONAL
      end

      private

      def tag(context, period)
        context.apply_regime(@regime_data) if @regime_data
        context.apply_seasonality(@seasonal_data) if @seasonal_data && @seasonal_data[:has_seasonal_pattern]
        context.sector = @sector if @sector
        context.discovered_period = period
      end

      # Detect market regime and print regime/period summary
      def detect_regime
        regime_data = SQA::MarketRegime.detect(@stock)
        puts "Current regime: #{regime_data[:type]} (#{regime_data[:strength]} strength)"

        regime_splits = SQA::MarketRegime.split_by_regime(@stock)

        puts "\nRegime periods:"
        regime_splits.each do |regime, periods|
          puts "  #{regime}: #{self.class.total_days(periods)} days across #{periods.size} periods"
        end

        regime_data
      end

      # Analyze seasonality and print summary
      def detect_seasonality
        seasonal_data = SQA::SeasonalAnalyzer.analyze(@stock)
        puts self.class.seasonal_report(seasonal_data)
        seasonal_data
      end
    end

    RULE = ("=" * 70).freeze

    CSV_HEADER = ['Pattern', 'Frequency', 'Avg Gain %', 'Avg Holding Days', 'Success Rate %', 'Conditions'].freeze

    # Which indicators to analyze, and their parameters
    DEFAULT_INDICATORS_CONFIG = {
      rsi: { period: 14, oversold: 30, overbought: 70 },
      macd: { fast: 12, slow: 26, signal: 9 },
      stoch: { k_period: 14, d_period: 3, oversold: 20, overbought: 80 },
      sma_cross: { short: 20, long: 50 },
      ema: { period: 20 },
      bbands: { period: 20, nbdev: 2.0 },
      volume: { period: 20, threshold: 1.5 }
    }.freeze

    extend Forwardable

    attr_reader :stock, :profitable_points, :patterns, :indicators_config

    def_delegators :@settings, :min_gain_percent, :min_loss_percent, :fpop, :inflection_window,
                   :max_fpl_risk, :required_fpl_directions

    # Date (or timestamp) column values of a stock's DataFrame
    def self.dates_of(stock)
      df = stock.df
      df[df.data.columns.include?("date") ? "date" : "timestamp"].to_a
    end

    def initialize(stock:, min_gain_percent: 10.0, min_loss_percent: nil, fpop: 10, inflection_window: 3, max_fpl_risk: nil,
                   required_fpl_directions: nil)
      @stock = stock
      # fpop: Future Period of Performance; inflection_window: window for
      # detecting local min/max; max_fpl_risk: optional max acceptable risk
      # (volatility); required_fpl_directions: optional [:UP, :DOWN, :UNCERTAIN, :FLAT]
      @settings = Settings.new(
        min_gain_percent: min_gain_percent, loss_threshold: min_loss_percent, fpop: fpop,
        inflection_window: inflection_window, max_fpl_risk: max_fpl_risk,
        required_fpl_directions: required_fpl_directions
      )
      @profitable_points = []
      @patterns = []
      @indicators_config = DEFAULT_INDICATORS_CONFIG.transform_values(&:dup)
    end

    # Main entry point: Discover patterns in historical data
    def discover_patterns(min_pattern_frequency: 2)
      print_discovery_header

      # Step 1: Find profitable inflection points
      find_profitable_points

      return [] if @profitable_points.empty?

      analyze_indicator_states                              # Step 2
      mine_patterns(min_frequency: min_pattern_frequency)   # Step 3
      calculate_pattern_statistics                          # Step 4

      @patterns
    end

    # Generate a trading strategy from discovered patterns
    def generate_strategy(pattern_index: 0, strategy_type: :proc)
      return nil if @patterns.empty?

      StrategyBuilder.new(@indicators_config).build(@patterns[pattern_index], strategy_type)
    end

    # Generate multiple strategies from top N patterns
    def generate_strategies(top_n: 5, strategy_type: :class)
      @patterns.take(top_n).map.with_index do |_pattern, i|
        generate_strategy(pattern_index: i, strategy_type: strategy_type)
      end
    end

    # Print discovered patterns
    def print_patterns(max_patterns: 10)
      shown = @patterns.take(max_patterns)

      puts <<~HEADER

        #{RULE}
        Discovered Patterns (Top #{shown.size})
        #{RULE}
      HEADER
      shown.each_with_index { |pattern, i| puts pattern.report(i + 1) }
      puts
    end

    # Export patterns to CSV
    def export_patterns(filename)
      require 'csv'

      rows = @patterns.each_with_index.map { |pattern, i| pattern.csv_row(i + 1) }
      File.write(filename, [CSV_HEADER, *rows].map(&:to_csv).join)

      puts "Patterns exported to #{filename}"
    end

    # Walk-forward validation - discover patterns with time-series cross-validation
    #
    # Splits data into train/test windows and rolls forward through history
    # to prevent overfitting. Only keeps patterns that work out-of-sample.
    #
    # @param train_size [Integer] Training window size in days
    # @param test_size [Integer] Testing window size in days
    # @param step_size [Integer] How many days to step forward each iteration
    # @return [Hash] Validation results with patterns and performance
    #
    def walk_forward_validate(train_size: 250, test_size: 60, step_size: 30)
      WalkForward.new(
        stock: @stock, settings: @settings.training_settings,
        train_size: train_size, test_size: test_size, step_size: step_size
      ).run
    end

    # Discover patterns with context (regime, seasonal, sector)
    #
    # @param analyze_regime [Boolean] Detect and filter by market regime
    # @param analyze_seasonal [Boolean] Detect seasonal patterns
    # @param sector [Symbol] Sector classification
    # @return [Array<Pattern>] Patterns with context metadata
    #
    def discover_context_aware_patterns(analyze_regime: true, analyze_seasonal: true, sector: nil)
      puts <<~HEADER

        #{RULE}
        Context-Aware Pattern Discovery
        #{RULE}
      HEADER

      analysis = ContextAnalysis.new(@stock, regime: analyze_regime, seasonal: analyze_seasonal, sector: sector).analyze
      patterns = discover_patterns
      analysis.tag_all(patterns)

      puts ContextAnalysis.summary(patterns)

      patterns
    end

    private

    def print_discovery_header
      puts <<~HEADER
        #{RULE}
        Strategy Generator: Discovering Profitable Patterns
        #{RULE}
        Target gain: ≥#{min_gain_percent}%
        Target loss: ≤#{min_loss_percent}%
        FPOP (Future Period of Performance): #{fpop} days
        Inflection window: #{inflection_window} days

      HEADER
    end

    # Step 1: Find all profitable inflection points
    def find_profitable_points
      puts "Step 1: Detecting inflection points and analyzing FPOP..."

      prices = @stock.df["adj_close_price"].to_a
      fpl_analysis = SQA::FPOP.fpl_analysis(prices, fpop: fpop)
      inflection_points = InflectionPoints.detect(prices, inflection_window)
      puts "  Found #{inflection_points.size} inflection points"

      scanner = ProfitScanner.new(prices, fpl_analysis, @settings).scan(inflection_points)
      @profitable_points.concat(scanner.points)

      print_profitable_points_summary(inflection_points.size, scanner.filter_counts)
    end

    # Print the Step 1 summary report (counts, success rate, FPL quality stats)
    def print_profitable_points_summary(analyzed, filter_counts)
      found = @profitable_points.size

      puts "  Inflection points analyzed: #{analyzed}"
      print_filter_counts(filter_counts)
      puts "  Profitable opportunities found: #{found}"
      puts "  Success rate: #{(found.to_f / analyzed * 100).round(2)}%" if analyzed.positive?

      print_fpl_quality_stats
      puts
    end

    # Print how many points each enabled FPL filter rejected
    def print_filter_counts(filter_counts)
      puts "  Filtered by risk: #{filter_counts[:risk]}" if max_fpl_risk
      puts "  Filtered by direction: #{filter_counts[:direction]}" if required_fpl_directions
    end

    # Print average FPL risk/magnitude and direction distribution, when available
    def print_fpl_quality_stats
      report = ProfitScanner.fpl_quality_report(@profitable_points)
      puts report if report
    end

    # Step 2: Calculate indicator states at each profitable point
    def analyze_indicator_states
      puts "Step 2: Analyzing indicator states at profitable points..."

      df = @stock.df
      series = { prices: df["adj_close_price"].to_a, volumes: df["volume"].to_a }
      cache = calculate_all_indicators(series[:prices], df["high_price"].to_a, df["low_price"].to_a)

      @profitable_points.each do |point|
        point.indicators = IndicatorStates.at(point.entry_index, cache, series, @indicators_config)
      end

      puts "  Analyzed #{@profitable_points.size} profitable points\n\n"
    end

    # Calculate all indicators once for efficiency
    def calculate_all_indicators(prices, highs, lows)
      IndicatorCache.build(@indicators_config, prices, highs, lows)
    rescue => e
      puts "  Warning: Indicator calculation failed: #{e.message}"
      {}
    end

    # Step 3: Mine patterns from indicator states
    def mine_patterns(min_frequency: 2)
      puts "Step 3: Mining patterns from indicator states..."

      @patterns = PatternMiner.mine(@profitable_points, min_frequency)

      puts "  Found #{@patterns.size} patterns (min frequency: #{min_frequency})\n\n"
    end

    # Step 4: Calculate pattern statistics, then re-sort by success rate and gain
    def calculate_pattern_statistics
      puts "Step 4: Calculating pattern statistics..."

      total_points = @profitable_points.size
      @patterns.each { |pattern| pattern.update_statistics(total_points) }
      @patterns.sort_by! { |p| [-p.success_rate, -p.avg_gain, -p.frequency] }

      puts "  Calculated statistics for #{@patterns.size} patterns\n\n"
    end
  end
end
