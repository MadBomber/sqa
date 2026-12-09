# lib/sqa/lab/backtest.rb
# frozen_string_literal: true

module SQA
  module Lab
    # A weight-based backtest: target positions in, statistics and trades out.
    #
    # Unlike SQA::Backtest (share-based, fills on the signal bar's close) this
    # engine fills at the next open, rebalances to the target fraction, and
    # charges a per-side cost on every change in weight. See Pnl.
    module Backtest
      Result = Data.define(:bars, :positions, :pnl, :stats, :trades, :trade_stats, :benchmark,
                           :fee, :warmup, :warnings) do
        def returns = pnl.returns
        def equity  = Stats.equity(Stats.sanitize(returns))
        def total_fees = pnl.costs.sum
      end

      module_function

      # @param bars [Bars]
      # @param positions [Array<Numeric, nil>] target weight per bar, computed on ALL of `bars`
      # @param fee [Float, nil] per-side cost; nil uses the market default
      # @param warmup [Integer] leading bars excluded from the P&L (indicator warm-up)
      # @return [Result]
      def run(bars, positions, fee: nil, warmup: 0)
        rate   = Costs.resolve(fee)
        scored = bars.slice(warmup..)
        pnl    = Pnl.price(scored, positions[warmup..], fee: rate)
        stats  = Stats.summarize(pnl.returns, scored.dates)
        trades = Trades.extract(pnl, scored.dates)

        Result.new(bars: scored, positions: positions[warmup..], pnl: pnl, stats: stats, trades: trades,
                   trade_stats: Trades.summarize(trades, pnl, stats.periods_per_year),
                   benchmark: Benchmark.buy_and_hold(scored), fee: rate, warmup: warmup,
                   warnings: warnings_for(rate, pnl))
      end

      def warnings_for(fee, pnl)
        notes = [Costs.warning(fee)]
        notes << 'the strategy never traded: every statistic is meaningless' if Pnl.count_trades(pnl.delta_w).zero?
        notes << 'gross exposure exceeds 1.0 on some bars: that is leverage' if pnl.held.any? { |weight| weight.abs > 1.0 + 1e-6 }
        notes.compact
      end
    end
  end
end
