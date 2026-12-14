# lib/sqa/strategry/common.rb

# This module needs to be extend'ed within
# a strategy class so that these common class
# methods are available in every trading strategy.

class SQA::Strategy
  module Common
    # Legacy pre-classified moving-average trend => signal
    TREND_SIGNALS = { up: :buy, down: :sell }.freeze

    # Reduce a raw indicator value to a single Float so strategies work whether
    # they are handed the latest value (Backtest) or the full series (Stream).
    # Returns nil for anything non-numeric (e.g. a legacy { trend: } hash).
    def latest(raw)
      case raw
      when Numeric then raw
      when Array   then raw.compact.last
      end
    end

    # The vector's price history when it holds at least +count+ prices,
    # otherwise nil.
    def prices_with_at_least(vector, count)
      prices = vector.prices if vector.respond_to?(:prices)
      prices if prices && prices.size >= count
    end

    # Shared trend-following logic for moving-average strategies (SMA/EMA).
    #
    # Accepts two vector shapes via +raw+ (the strategy's indicator value read
    # off the vector):
    #   * legacy pre-classified hash: { trend: :up | :down }
    #   * numeric latest value or full series; otherwise the moving average is
    #     computed from +prices+ via the given block. Price above its moving
    #     average is an uptrend (buy); below is a downtrend (sell).
    #
    # @param raw [Hash, Numeric, Array, nil] indicator value off the vector
    # @param prices [Array<Numeric>, nil] price history
    # @param period [Integer] moving-average period
    # @yieldparam prices [Array<Numeric>] price history
    # @yieldparam period [Integer] moving-average period
    # @yieldreturn [Array<Numeric>] the moving-average series
    # @return [Symbol] :buy, :sell, or :hold
    def moving_average_trade(raw, prices, period)
      return TREND_SIGNALS.fetch(raw[:trend], :hold) if raw.is_a?(Hash)
      return :hold unless prices && prices.size >= period

      price_vs_average(prices.last, latest(raw) || latest(yield(prices, period)))
    end

    # Price above its moving average is an uptrend (:buy), below is a
    # downtrend (:sell); equal or missing values hold.
    def price_vs_average(price, average)
      return :hold if average.nil? || price.nil?

      if    price > average then :buy
      elsif price < average then :sell
      else  :hold
      end
    end

    def trade_against(vector)
      return :hold unless respond_to? :trade

      recommendation = trade(vector)

      if recommendation == :sell
        :buy
      elsif recommendation == :buy
        :sell
      else
        :hold
      end
    end

    def desc
      doc_filename 	= name.split('::').last.downcase + ".md"
      doc_path 			= Pathname.new(__dir__) + doc_filename

      doc = if doc_path.exist?
              doc_path.read
            else
              "A description of #{name} is not available"
            end

      puts doc
    end
  end
end
