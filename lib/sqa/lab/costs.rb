# lib/sqa/lab/costs.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Default per-side trading cost. A backtest that trades for free is the
    # most common way to manufacture an edge, so the Lab never defaults to 0.
    #
    # Each rate is ONE side (the engine charges |change in weight| x fee on
    # every position change) and is meant to cover commission, spread and
    # slippage together: a conservative default, not a broker quote.
    module Costs
      DEFAULT_FEES = {
        us_stock: 0.001, # 10 bps per side
        us_etf: 0.0005   # liquid index ETFs: tighter spread
      }.freeze

      # Used for a market the table does not cover.
      UNCOVERED_FEE = 0.001

      module_function

      # @param fee [Float, nil] an explicit per-side rate, or nil for the default
      # @param market [Symbol] key into DEFAULT_FEES
      # @return [Float] the per-side rate to backtest with
      def resolve(fee = nil, market: :us_stock)
        return DEFAULT_FEES.fetch(market, UNCOVERED_FEE) if fee.nil?
        raise Error, "fee must be a finite number >= 0, got #{fee.inspect}" unless fee.is_a?(Numeric) && fee.finite? && !fee.negative?

        fee.to_f
      end

      # @return [String, nil] a warning when the cost assumption is unrealistic
      def warning(fee)
        return 'fee is 0: results assume free trading and will overstate any edge' if fee.zero?

        nil
      end
    end
  end
end
