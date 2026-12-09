# lib/sqa/lab/sensitivity.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Execution-sensitivity grid: how fragile is the result to the two things a
    # backtest always gets slightly wrong -- how fast you trade and what it costs?
    #
    # * delays: the same positions filled k bars late
    # * fees: the same positions at the base cost plus an extra per-side cost
    # * breakeven_fee: the per-side cost at which the gross profit is gone
    #
    # A strategy whose Sharpe collapses with a one-bar delay, or whose
    # breakeven cost is close to its assumed cost, has no margin for reality.
    module Sensitivity
      DELAYS     = [0, 1, 2, 3, 5, 10].freeze
      EXTRA_FEES = [0.0, 0.0005, 0.001, 0.002, 0.005].freeze

      Cell   = Data.define(:sharpe, :annual_return, :max_drawdown)
      Result = Data.define(:delays, :fees, :breakeven_fee, :turnover_per_year, :base_fee) do
        # Sharpe kept after a one-bar delay, as a fraction of the undelayed Sharpe.
        def delay_retention
          base = delays[0].sharpe
          base.positive? ? delays[1].sharpe / base : nil
        end

        # How many times the assumed cost the strategy could bear.
        def fee_headroom = base_fee.positive? && breakeven_fee ? breakeven_fee / base_fee : nil
      end

      module_function

      # @param bars [Bars]
      # @param positions [Array<Numeric, nil>] target weights (already trimmed of warm-up)
      # @param fee [Float] the per-side cost the backtest used
      # @return [Result]
      def run(bars, positions, fee:)
        target = Pnl.fill_forward(positions)
        gross  = Pnl.price(bars, target, fee: 0.0)
        volume = gross.delta_w.sum(&:abs)
        years  = bars.size / Stats.periods_per_year(bars.dates)

        Result.new(delays: DELAYS.to_h { |k| [k, cell(bars, Pnl.lag(target, k), fee)] },
                   fees: EXTRA_FEES.to_h { |extra| [extra, cell(bars, target, fee + extra)] },
                   breakeven_fee: volume.positive? ? gross.returns.sum / volume : nil,
                   turnover_per_year: years.positive? ? volume / years : 0.0, base_fee: fee)
      end

      def cell(bars, positions, fee)
        stats = Stats.summarize(Pnl.price(bars, positions, fee: fee).returns, bars.dates)
        Cell.new(sharpe: stats.sharpe, annual_return: stats.annual_return, max_drawdown: stats.max_drawdown)
      end
    end
  end
end
