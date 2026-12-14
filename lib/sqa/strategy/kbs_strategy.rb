# frozen_string_literal: true

require 'kbs'
require 'kbs/dsl'

#
# Knowledge-Based Strategy using RETE Forward Chaining
#
# This strategy uses a rule-based system with the RETE algorithm for
# forward-chaining inference. It allows defining complex trading rules
# that react to market conditions.
#
# The strategy asserts facts about market conditions (RSI, trends, volume, etc.)
# and fires rules when patterns are matched.
#
# DSL Keywords:
#   - on        : Assert a condition (fact must exist)
#   - without   : Negated condition (fact must NOT exist)
#   - perform   : Define action to execute when rule fires
#   - execute   : Alias for perform
#   - action    : Alias for perform
#
# Example:
#   strategy = SQA::Strategy::KBS.new
#
#   # Capture kb for use in perform blocks
#   kb = strategy.kb
#
#   # Define custom rules using the DSL
#   strategy.add_rule :buy_oversold_uptrend do
#     on :rsi, { level: :oversold }
#     on :trend, { direction: :up }
#     without :position
#
#     perform do
#       kb.assert(:signal, { action: :buy, confidence: :high })
#     end
#   end
#
#   # Execute strategy
#   signal = strategy.trade(vector)
#
# Note: Use 'kb.assert' (not just 'assert') in perform blocks to access the knowledge base.
#

module SQA
  class Strategy
    class KBS
      attr_reader :kb, :default_rules_loaded

      def initialize(load_defaults: true)
        @kb = ::KBS::DSL::KnowledgeBase.new
        @default_rules_loaded = false
        @last_signal = :hold

        load_default_rules if load_defaults
      end

      # Main strategy interface - compatible with SQA::Strategy framework
      def self.trade(vector)
        strategy = new
        strategy.execute(vector)
      end

      # Execute strategy with given market data
      def execute(vector)
        # Reset working memory
        @kb.reset

        # Assert facts from vector
        assert_market_facts(vector)

        # Run the inference engine
        @kb.run

        # Query for trading signal
        determine_signal
      end

      # Add a custom trading rule
      #
      # Example:
      #   add_rule :buy_dip do
      #     on :rsi, { value: ->(v) { v < 30 } }
      #     on :macd, { signal: :bullish }
      #     perform { kb.assert(:signal, { action: :buy, confidence: :high }) }
      #   end
      #
      # Note: Use `kb.assert` in perform blocks, not just `assert`
      def add_rule(name, &)
        # Capture kb reference for use in perform blocks

        # Define the rule with kb available in closure
        @kb.instance_eval do
          rule(name, &)
        end

        self
      end

      # Assert a fact into working memory
      def assert_fact(type, attributes = {})
        @kb.assert(type, attributes)
      end

      # Query facts from working memory
      def query_facts(type, pattern = {})
        @kb.query(type, pattern)
      end

      # Print current working memory (for debugging)
      def print_facts
        @kb.print_facts
      end

      # Print all rules (for debugging)
      def print_rules
        @kb.print_rules
      end

      private

      # Assert market condition facts from the data vector
      def assert_market_facts(vector)
        assert_rsi_facts(vector)
        assert_macd_facts(vector)
        assert_trend_facts(vector)
        assert_sma_crossover_facts(vector)
        assert_volume_facts(vector)
        assert_stochastic_facts(vector)
        assert_bollinger_facts(vector)
      end

      # The vector's +name+ attribute, or nil when the vector lacks it.
      def vector_value(vector, name)
        vector.public_send(name) if vector.respond_to?(name)
      end

      # RSI facts
      def assert_rsi_facts(vector)
        rsi = vector_value(vector, :rsi)
        return unless rsi

        rsi_value = Array(rsi).last
        assert_fact(:rsi, { value: rsi_value, level: FactClassifier.rsi_level(rsi_value) })
      end

      # MACD facts
      def assert_macd_facts(vector)
        macd = vector_value(vector, :macd)
        return unless macd

        macd_line, signal_line, histogram = macd
        return unless macd_line && signal_line

        assert_fact(:macd, {
          line: Array(macd_line).last,
          signal: Array(signal_line).last,
          histogram: Array(histogram).last,
          crossover: FactClassifier.crossover(macd_line, signal_line)
        })
      end

      # Price trend facts
      def assert_trend_facts(vector)
        prices = vector_value(vector, :prices)
        return unless prices && prices.size >= 20

        assert_fact(:trend, FactClassifier.trend_facts(prices))
      end

      # SMA facts
      def assert_sma_crossover_facts(vector)
        short_series = vector_value(vector, :sma_short)
        long_series  = vector_value(vector, :sma_long)
        return unless short_series && long_series

        short_sma = Array(short_series).last
        long_sma  = Array(long_series).last

        assert_fact(:sma_crossover, {
          short: short_sma,
          long: long_sma,
          signal: FactClassifier.sma_crossover_signal(short_sma, long_sma)
        })
      end

      # Volume facts
      def assert_volume_facts(vector)
        # SQA::Stream vectors carry :volumes; other callers pass :volume
        series = vector_value(vector, :volumes) || vector_value(vector, :volume)
        return unless series

        volumes = Array(series)
        return unless volumes.size >= 20

        current_volume = volumes.last
        avg_volume = volumes.last(20).sum / 20.0

        assert_fact(:volume, {
          current: current_volume,
          average: avg_volume,
          level: FactClassifier.volume_level(current_volume, avg_volume)
        })
      end

      # Stochastic facts
      def assert_stochastic_facts(vector)
        stoch_k = vector_value(vector, :stoch_k)
        stoch_d = vector_value(vector, :stoch_d)
        return unless stoch_k && stoch_d

        k_value = Array(stoch_k).last

        assert_fact(:stochastic, {
          k: k_value,
          d: Array(stoch_d).last,
          zone: FactClassifier.stoch_zone(k_value),
          crossover: FactClassifier.crossover(stoch_k, stoch_d)
        })
      end

      # Bollinger Bands facts
      def assert_bollinger_facts(vector)
        upper  = vector_value(vector, :bb_upper)
        lower  = vector_value(vector, :bb_lower)
        prices = vector_value(vector, :prices)
        return unless upper && lower && prices

        bands = [prices, upper, lower, vector_value(vector, :bb_middle)].map { |series| Array(series).last }
        assert_fact(:bollinger, FactClassifier.bollinger_facts(*bands))
      end

      # Determine final trading signal from asserted signal facts
      def determine_signal
        # Query for signal facts
        buy_signals = query_facts(:signal, { action: :buy })
        sell_signals = query_facts(:signal, { action: :sell })

        # Count confidence levels
        buy_confidence = calculate_confidence(buy_signals)
        sell_confidence = calculate_confidence(sell_signals)

        # Determine signal based on confidence
        @last_signal = if buy_confidence > sell_confidence && buy_confidence >= 0.5
                         :buy
                       elsif sell_confidence > buy_confidence && sell_confidence >= 0.5
                         :sell
                       else
                         :hold
                       end

        @last_signal
      end

      # Calculate aggregate confidence from multiple signals
      def calculate_confidence(signals)
        return 0.0 if signals.empty?

        total_confidence = signals.sum do |fact|
          case fact.attributes[:confidence]
          when :high then 1.0
          when :medium then 0.6
          when :low then 0.3
          else 0.5
          end
        end

        total_confidence / signals.size.to_f
      end

      # Declarative table of default rules: each entry lists the fact
      # conditions to match (in :on order) and the signal to assert when
      # the rule fires.
      DEFAULT_RULE_DEFINITIONS = [
        { name: :buy_oversold_uptrend,
          conditions: [[:rsi, { level: :oversold }], [:trend, { short_term: :up }]],
          signal: { action: :buy, confidence: :high, reason: :oversold_uptrend } },
        { name: :sell_overbought_downtrend,
          conditions: [[:rsi, { level: :overbought }], [:trend, { short_term: :down }]],
          signal: { action: :sell, confidence: :high, reason: :overbought_downtrend } },
        { name: :buy_macd_bullish,
          conditions: [[:macd, { crossover: :bullish }], [:trend, { medium_term: :up }]],
          signal: { action: :buy, confidence: :medium, reason: :macd_crossover } },
        { name: :sell_macd_bearish,
          conditions: [[:macd, { crossover: :bearish }], [:trend, { medium_term: :down }]],
          signal: { action: :sell, confidence: :medium, reason: :macd_crossover } },
        { name: :buy_bb_lower,
          conditions: [[:bollinger, { position: :below }], [:trend, { short_term: :up }]],
          signal: { action: :buy, confidence: :medium, reason: :bollinger_bounce } },
        { name: :sell_bb_upper,
          conditions: [[:bollinger, { position: :above }], [:trend, { short_term: :down }]],
          signal: { action: :sell, confidence: :medium, reason: :bollinger_resistance } },
        { name: :buy_stoch_oversold,
          conditions: [[:stochastic, { zone: :oversold, crossover: :bullish }], [:volume, { level: :high }]],
          signal: { action: :buy, confidence: :high, reason: :stoch_oversold_volume } },
        { name: :sell_stoch_overbought,
          conditions: [[:stochastic, { zone: :overbought, crossover: :bearish }], [:volume, { level: :high }]],
          signal: { action: :sell, confidence: :high, reason: :stoch_overbought_volume } },
        { name: :buy_golden_cross,
          conditions: [[:sma_crossover, { signal: :bullish }], [:volume, { level: :high }]],
          signal: { action: :buy, confidence: :high, reason: :golden_cross } },
        { name: :sell_death_cross,
          conditions: [[:sma_crossover, { signal: :bearish }], [:volume, { level: :high }]],
          signal: { action: :sell, confidence: :high, reason: :death_cross } }
      ].freeze
      private_constant :DEFAULT_RULE_DEFINITIONS

      # Load default trading rules
      def load_default_rules
        return if @default_rules_loaded

        DEFAULT_RULE_DEFINITIONS.each { |definition| add_default_rule(definition) }

        @default_rules_loaded = true
        self
      end

      # Register a single default rule from its declarative definition.
      def add_default_rule(definition)
        kb = @kb
        conditions = definition[:conditions]
        signal = definition[:signal]

        add_rule(definition[:name]) do
          conditions.each { |type, pattern| on(type, pattern) }
          perform { kb.assert(:signal, signal) }
        end
      end
    end

    # Classifies raw indicator values into the symbolic levels the KBS rules
    # match on. Every method is a pure function of its arguments.
    module KBS::FactClassifier
      module_function

      def rsi_level(value)
        return :oversold if value < 30
        return :overbought if value > 70

        :neutral
      end

      # :bullish when +fast+ crosses above +slow+ over the last two bars,
      # :bearish when it crosses below, :none otherwise (or too little data).
      def crossover(fast, slow)
        return :none if fast.size < 2 || slow.size < 2

        prev_fast, curr_fast = fast.last(2)
        prev_slow, curr_slow = slow.last(2)

        if prev_fast <= prev_slow && curr_fast > curr_slow
          :bullish
        elsif prev_fast >= prev_slow && curr_fast < curr_slow
          :bearish
        else
          :none
        end
      end

      # Short/medium-term direction and strength of a price series
      # (at least 20 prices; medium term falls back to short term below 50).
      def trend_facts(prices)
        recent_trend = price_trend(prices.last(20))
        medium_trend = prices.size >= 50 ? price_trend(prices.last(50)) : recent_trend

        { short_term: recent_trend, medium_term: medium_trend, strength: trend_strength(prices) }
      end

      # Compare the mean of the second half of +prices+ with the first half.
      def price_trend(prices)
        return :neutral if prices.size < 2

        half = prices.size / 2
        direction_of(mean(prices[0...half]), mean(prices[half..]))
      end

      def direction_of(before, after)
        if after > before * 1.02
          :up
        elsif after < before * 0.98
          :down
        else
          :neutral
        end
      end

      def trend_strength(prices)
        return :weak if prices.size < 10

        avg_change = mean(prices.each_cons(2).map { |a, b| (b - a) / a.to_f }).abs
        return :strong if avg_change > 0.02
        return :moderate if avg_change > 0.01

        :weak
      end

      def mean(values)
        values.sum / values.size.to_f
      end

      def sma_crossover_signal(short_sma, long_sma)
        return :bullish if short_sma > long_sma
        return :bearish if short_sma < long_sma

        :neutral
      end

      def volume_level(current, average)
        ratio = current / average.to_f
        return :high if ratio > 1.5
        return :low if ratio < 0.5

        :normal
      end

      def stoch_zone(value)
        return :oversold if value < 20
        return :overbought if value > 80

        :neutral
      end

      def bollinger_facts(price, upper, lower, middle)
        { price: price, upper: upper, lower: lower, middle: middle, position: bb_position(price, lower, upper) }
      end

      def bb_position(price, lower, upper)
        return :below if price < lower
        return :above if price > upper

        :inside
      end
    end
  end
end
