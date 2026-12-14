# lib/sqa/lab/quality.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Quality gates: turns an evaluation's raw numbers into checks and a verdict.
    #
    #   :fail    -- the result cannot be trusted at all (look-ahead, no trades)
    #   :caution -- it ran, but at least one sign of overfitting or fragility
    #   :pass    -- nothing here argues against it (which is not a promise)
    #
    # The thresholds are judgment calls, kept in one place so they can be
    # argued with. A gate reports; the decision stays with the human.
    module Quality
      MIN_TRADES          = 30   # fewer round trips than this is an anecdote
      MIN_PEAK_ROBUSTNESS = 0.5  # neighbourhood keeps at least half the peak's Sharpe
      MIN_WFE             = 0.5  # out-of-sample keeps at least half the in-sample Sharpe
      MIN_DELAY_RETENTION = 0.5  # Sharpe kept after a one-bar execution delay
      MIN_FEE_HEADROOM    = 2.0  # breakeven cost at least twice the assumed cost

      Check = Data.define(:id, :level, :message) do
        def problem? = level != :pass
      end

      module_function

      # @param evaluation [Evaluation]
      # @return [Array<Check>]
      def checks(evaluation)
        [lookahead(evaluation.lookahead), backtest_checks(evaluation.backtest), mcpt(evaluation.mcpt),
         scan_checks(evaluation), sensitivity_checks(evaluation.sensitivity)].flatten.compact
      end

      def scan_checks(evaluation) = [plateau(evaluation.scan, evaluation.current), walk_forward(evaluation.walk_forward)]

      def backtest_checks(backtest) = [costs(backtest), trades(backtest), benchmark(backtest)]

      def sensitivity_checks(sensitivity) = [delay(sensitivity), fee_headroom(sensitivity)]

      # @param checks [Array<Check>]
      # @return [Symbol] :fail, :caution or :pass
      def verdict(checks)
        levels = checks.map(&:level)
        return :fail if levels.include?(:fail)

        levels.include?(:warn) ? :caution : :pass
      end

      def check(id, level, message) = Check.new(id: id, level: level, message: message)

      def lookahead(result)
        case result.verdict
        when :pass then check(:lookahead, :pass, "no look-ahead found across #{result.cuts.size} truncations")
        when :leak then check(:lookahead, :fail, "LOOK-AHEAD: the signal on #{result.leak_date} changes when later bars are removed")
        else check(:lookahead, :warn, 'look-ahead NOT verified: the signal is not deterministic')
        end
      end

      def costs(backtest)
        fee = backtest.fee
        return check(:costs, :warn, Costs.warning(fee)) if fee.zero?

        check(:costs, :pass, "per-side cost #{pct(fee, 2)} applied to every position change")
      end

      def trades(backtest)
        count = backtest.trade_stats.count
        return check(:trades, :fail, 'the strategy never traded: there is nothing to evaluate') if count.zero?
        return check(:trades, :pass, "#{count} trades") if count >= MIN_TRADES

        check(:trades, :warn, "only #{count} trades (fewer than #{MIN_TRADES}): too few to tell skill from luck")
      end

      def benchmark(backtest)
        ours   = backtest.stats
        theirs = backtest.benchmark
        text   = "Sharpe #{num(ours.sharpe)} vs #{num(theirs.sharpe)}, " \
                 "return #{pct(ours.total_return)} vs #{pct(theirs.total_return)}"
        return check(:benchmark, :pass, "beat buy-and-hold on risk-adjusted return (#{text})") if ours.sharpe > theirs.sharpe

        check(:benchmark, :warn, "trailed buy-and-hold (#{text})")
      end

      def mcpt(result)
        return check(:mcpt, :fail, 'permutation test impossible: the strategy has no return variance') unless result.valid?

        text = "p = #{num(result.p_value, 3)} over #{result.permutations} permutations"
        return check(:mcpt, :pass, "timing beat chance (#{text})") if result.significant?

        check(:mcpt, :warn, "timing is not distinguishable from chance (#{text})")
      end

      def plateau(scan, current)
        return check(:plateau, :warn, 'no parameter scan was run') if scan.nil?

        [edge_check(scan), robustness_check(scan), current_check(scan, current)]
      end

      def edge_check(scan)
        return nil unless scan.on_edge?

        check(:plateau_edge, :warn, 'the best plateau is still on the border of the scanned range: the optimum may lie outside it')
      end

      def robustness_check(scan)
        robustness = scan.peak_robustness
        return nil if robustness.nil?
        share = pct(robustness, 0)
        if robustness < MIN_PEAK_ROBUSTNESS
          return check(:plateau, :warn,
                       "isolated peak: neighbours keep only #{share} of the best cell's Sharpe")
        end

        check(:plateau, :pass, "broad plateau: the best cell keeps #{share} of its Sharpe across its neighbours")
      end

      def current_check(scan, current)
        return nil if [scan.best_row, scan.best_col] == current

        check(:plateau_params, :warn,
              "current parameters #{current.inspect} are not the plateau pick [#{scan.best_row}, #{scan.best_col}]")
      end

      def walk_forward(result)
        return check(:walk_forward, :warn, 'walk-forward was not run (too little history)') if result.nil?
        oos_sharpe = result.oos_stats.sharpe
        return check(:walk_forward, :warn, 'out-of-sample Sharpe is not positive') unless oos_sharpe.positive?

        wfe = result.wfe
        return check(:walk_forward, :warn, 'in-sample Sharpe too weak to compute walk-forward efficiency') if wfe.nil?

        text = "WFE #{num(wfe)} (out-of-sample Sharpe #{num(oos_sharpe)} vs in-sample #{num(result.is_sharpe)})"
        return check(:walk_forward, :pass, text) if wfe >= MIN_WFE

        check(:walk_forward, :warn, "#{text}: most of the edge did not survive out of sample")
      end

      def delay(sensitivity)
        retention = sensitivity.delay_retention
        return nil if retention.nil?
        return check(:delay, :pass, "a one-bar delay keeps #{pct(retention, 0)} of the Sharpe") if retention >= MIN_DELAY_RETENTION

        check(:delay, :warn, "fragile to timing: a one-bar delay keeps only #{pct(retention, 0)} of the Sharpe")
      end

      def fee_headroom(sensitivity)
        headroom = sensitivity.fee_headroom
        return nil if headroom.nil?

        text = "breakeven cost is #{pct(sensitivity.breakeven_fee, 2)} per side (#{num(headroom, 1)}x the assumed cost)"
        headroom >= MIN_FEE_HEADROOM ? check(:fee_headroom, :pass, text) : check(:fee_headroom, :warn, "thin margin: #{text}")
      end

      def num(value, digits = 2) = Report.num(value, digits)

      def pct(value, digits = 1) = Report.pct(value, digits)
    end
  end
end
