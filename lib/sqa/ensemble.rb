# lib/sqa/ensemble.rb
# frozen_string_literal: true

module SQA
  ##
  # Ensemble - Combine multiple trading strategies
  #
  # Provides methods for:
  # - Majority voting
  # - Weighted voting based on past performance
  # - Meta-learning (strategy selection)
  # - Strategy rotation based on market conditions
  # - Confidence-based aggregation
  #
  # @example Simple majority voting
  #   ensemble = SQA::Ensemble.new(
  #     strategies: [SQA::Strategy::RSI, SQA::Strategy::MACD, SQA::Strategy::BollingerBands]
  #   )
  #   signal = ensemble.signal(vector)
  #   # => :buy (if 2 out of 3 say :buy)
  #
  class Ensemble
    attr_accessor :strategies, :weights, :performance_history

    # Smoothing factor for the confidence-score moving average
    CONFIDENCE_ALPHA = 0.1

    # Prediction outcome => score: any truthy outcome scores 1.0, false/nil 0.0
    OUTCOME_SCORES = Hash.new(1.0).merge(false => 0.0, nil => 0.0).freeze

    ##
    # Initialize ensemble
    #
    # @param strategies [Array<Class>] Array of strategy classes
    # @param voting_method [Symbol] :majority, :weighted, :unanimous, :confidence
    # @param weights [Array<Float>] Optional weights for weighted voting
    #
    def initialize(strategies:, voting_method: :majority, weights: nil)
      @strategies = strategies
      @voting_method = voting_method
      @weights = [weights, equal_weights].compact.first
      @performance_history = Hash.new { |h, k| h[k] = [] }
      @confidence_scores = Hash.new(0.5)
    end

    ##
    # Generate ensemble signal
    #
    # @param vector [OpenStruct] Market data vector
    # @return [Symbol] :buy, :sell, or :hold
    #
    def signal(vector)
      case @voting_method
      when :weighted
        weighted_vote(vector)
      when :unanimous
        unanimous_vote(vector)
      when :confidence
        confidence_vote(vector)
      else
        # :majority and any unrecognized voting_method both fall back to majority vote
        majority_vote(vector)
      end
    end

    ##
    # Majority voting
    #
    # @param vector [OpenStruct] Market data
    # @return [Symbol] Signal with most votes
    #
    def majority_vote(vector)
      # Return signal with most votes
      top_score(collect_votes(vector)) { 1 }
    end

    ##
    # Weighted voting based on strategy performance
    #
    # @param vector [OpenStruct] Market data
    # @return [Symbol] Weighted signal
    #
    def weighted_vote(vector)
      # Return signal with highest weighted score
      top_score(collect_votes(vector)) { |idx| @weights[idx] }
    end

    ##
    # Unanimous voting (all strategies must agree)
    #
    # @param vector [OpenStruct] Market data
    # @return [Symbol] :buy/:sell only if unanimous, otherwise :hold
    #
    def unanimous_vote(vector)
      votes = collect_votes(vector)

      # All must agree
      %i[buy sell].find { |action| votes.all?(action) } || :hold
    end

    ##
    # Confidence-based voting
    #
    # Weight votes by strategy confidence scores.
    #
    # @param vector [OpenStruct] Market data
    # @return [Symbol] Signal weighted by confidence
    #
    def confidence_vote(vector)
      top_score(collect_votes(vector)) { |idx| @confidence_scores[@strategies[idx]] || 0.5 }
    end

    ##
    # Update strategy weights based on performance
    #
    # Adjust weights to favor better-performing strategies.
    #
    # @param strategy_index [Integer] Index of strategy
    # @param performance [Float] Performance metric (e.g., return)
    #
    def update_weight(strategy_index, performance)
      @performance_history[@strategies[strategy_index]] << performance

      # Recalculate weights based on recent performance
      recalculate_weights
    end

    ##
    # Update confidence score for strategy
    #
    # @param strategy_class [Class] Strategy class
    # @param correct [Boolean] Was the prediction correct?
    #
    def update_confidence(strategy_class, correct)
      current = @confidence_scores[strategy_class]

      # Exponential moving average of correctness (1.0 correct, 0.0 wrong)
      @confidence_scores[strategy_class] = current + (CONFIDENCE_ALPHA * (OUTCOME_SCORES[correct] - current))
    end

    ##
    # Select best strategy for current market conditions
    #
    # Meta-learning approach: choose the strategy most likely to succeed.
    #
    # @param market_regime [Symbol] Current market regime (:bull, :bear, :sideways)
    # @param volatility [Symbol] Volatility regime (:low, :medium, :high)
    # @return [Class] Best strategy class for conditions
    #
    def select_strategy(market_regime:, volatility: :medium)
      # Strategy performance by market condition
      # This could be learned from historical data
      strategy_preferences = {
        bull: {
          low: SQA::Strategy::EMA,
          medium: SQA::Strategy::MACD,
          high: SQA::Strategy::BollingerBands
        },
        bear: {
          low: SQA::Strategy::RSI,
          medium: SQA::Strategy::RSI,
          high: SQA::Strategy::BollingerBands
        },
        sideways: {
          low: SQA::Strategy::MR,
          medium: SQA::Strategy::MR,
          high: SQA::Strategy::BollingerBands
        }
      }

      # Return preferred strategy or fall back to best performer
      strategy_preferences.dig(market_regime, volatility) ||
        best_performing_strategy
    end

    ##
    # Rotate strategies based on market conditions
    #
    # @param stock [SQA::Stock] Stock object
    # @return [Class] Strategy to use
    #
    def rotate(stock)
      market_regime, volatility = SQA::MarketRegime.detect(stock).values_at(:type, :volatility)

      select_strategy(market_regime:, volatility:)
    end

    ##
    # Get ensemble statistics
    #
    # @return [Hash] Performance statistics
    #
    def statistics
      {
        num_strategies: @strategies.size,
        weights: @weights,
        confidence_scores: @confidence_scores,
        best_strategy: best_performing_strategy,
        worst_strategy: worst_performing_strategy,
        performance_history: @performance_history
      }
    end

    ##
    # Backtest ensemble vs individual strategies
    #
    # @param stock [SQA::Stock] Stock to backtest
    # @param initial_capital [Float] Starting capital
    # @return [Hash] Comparison results
    #
    def backtest_comparison(stock, initial_capital: 10_000)
      results = {}

      # Backtest ensemble
      ensemble_backtest = SQA::Backtest.new(
        stock: stock,
        strategy: self,
        initial_capital: initial_capital
      )
      results[:ensemble] = ensemble_backtest.run

      # Backtest each individual strategy
      @strategies.each do |strategy_class|
        individual_backtest = SQA::Backtest.new(
          stock: stock,
          strategy: strategy_class,
          initial_capital: initial_capital
        )
        results[strategy_class.name] = individual_backtest.run
      end

      results
    end

    ##
    # Not supported at class level: an ensemble needs its strategies, so use
    # an instance's #trade.
    #
    # @param _vector [OpenStruct] Market data (ignored)
    # @raise [NotImplementedError] Always
    #
    def self.trade(_vector)
      # This won't work for class method, use instance instead
      raise NotImplementedError, "Use ensemble instance, not class"
    end

    ##
    # Instance method for compatibility
    #
    def trade(vector)
      signal(vector)
    end

    private

    ##
    # Collect votes from all strategies
    #
    def collect_votes(vector)
      @strategies.map do |strategy_class|
        strategy_class.trade(vector)
      rescue StandardError
        # If strategy fails, default to :hold
        :hold
      end
    end

    ##
    # Sum each signal's score over +votes+; the block gives the score of the
    # vote at a strategy index. Ties go to :buy, then :sell, then :hold.
    #
    # @return [Symbol] the highest-scoring signal
    #
    def top_score(votes)
      scores = { buy: 0.0, sell: 0.0, hold: 0.0 }
      votes.each_with_index { |vote, idx| scores[vote] += yield(idx) }
      scores.max_by { |_signal, score| score }.first
    end

    ##
    # Equal weights summing to 1.0, one per strategy
    #
    def equal_weights
      Array.new(@strategies.size, 1.0 / @strategies.size)
    end

    ##
    # Mean of +values+, or 0.0 when there are none
    #
    def mean_or_zero(values)
      values.empty? ? 0.0 : values.sum / values.size.to_f
    end

    ##
    # Shift +values+ so they are all positive when any is negative
    #
    def shift_positive(values)
      min_value = values.min
      return values unless min_value.negative?

      values.map { |value| value - min_value + 0.01 }
    end

    ##
    # Recalculate weights based on performance history
    #
    def recalculate_weights
      # Use recent performance (last 10 trades), shifted positive
      recent_performance = shift_positive(
        @strategies.map { |strategy_class| mean_or_zero(@performance_history[strategy_class].last(10)) }
      )

      # Normalize to sum to 1.0
      total = recent_performance.sum
      @weights = total.zero? ? equal_weights : recent_performance.map { |perf| perf / total }
    end

    ##
    # Each strategy paired with its average performance
    #
    def average_performance
      @strategies.map { |strategy_class| [strategy_class, mean_or_zero(@performance_history[strategy_class])] }
    end

    ##
    # Find best performing strategy
    #
    def best_performing_strategy
      return @strategies.first if @performance_history.empty?

      average_performance.max_by { |_strategy, avg| avg }&.first || @strategies.first
    end

    ##
    # Find worst performing strategy
    #
    def worst_performing_strategy
      return @strategies.first if @performance_history.empty?

      average_performance.min_by { |_strategy, avg| avg }&.first || @strategies.first
    end
  end
end
