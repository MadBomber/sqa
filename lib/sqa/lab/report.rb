# lib/sqa/lab/report.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Renders an Evaluation as Markdown.
    #
    # Reporting rules, borrowed because they stop a report from flattering its
    # subject: the FIRST sentence compares the strategy with buy-and-hold; a
    # missing number is printed as "n/a", never as 0; numbers are reported as
    # computed; and the limits of the analysis are stated in the report itself.
    module Report
      ICONS    = { pass: 'PASS', warn: 'WARN', fail: 'FAIL' }.freeze
      VERDICTS = {
        pass: 'PASS - no gate argues against this result',
        caution: 'CAUTION - it ran, but at least one sign of overfitting or fragility',
        fail: 'FAIL - this result cannot be trusted'
      }.freeze
      DISCLAIMER = 'Educational analysis only, not investment advice. A backtest describes the past; ' \
                   'trading can lose all of your money.'

      module_function

      # @param evaluation [Evaluation]
      # @return [String]
      def markdown(evaluation)
        test = evaluation.backtest
        [header(evaluation), headline(test), verdict_section(evaluation), performance(test), trades(test),
         *validation_sections(evaluation), notes(evaluation.notes), "_#{DISCLAIMER}_"].compact.join("\n\n")
      end

      # Validation, walk-forward, execution-sensitivity and regime sections.
      def validation_sections(evaluation)
        [validation(evaluation), walk_forward(evaluation.walk_forward), sensitivity(evaluation.sensitivity),
         regimes(evaluation.regimes)]
      end

      # @return [Hash] headline numbers for JSON / tool output
      def summary(evaluation)
        { name: evaluation.name, symbol: evaluation.symbol, params: evaluation.current,
          verdict: evaluation.verdict, **backtest_summary(evaluation.backtest), **validation_summary(evaluation),
          checks: evaluation.checks.map(&:to_h), notes: evaluation.notes }
      end

      def backtest_summary(test)
        trade_stats = test.trade_stats
        { headline: headline(test), strategy: stats_hash(test.stats), buy_and_hold: stats_hash(test.benchmark),
          trades: trade_stats.count, win_rate: trade_stats.win_rate, fee_per_side: test.fee }
      end

      def validation_summary(evaluation)
        scan = evaluation.scan
        walk = evaluation.walk_forward
        { mcpt_p_value: evaluation.mcpt.p_value, lookahead: evaluation.lookahead.verdict,
          plateau_params: scan && [scan.best_row, scan.best_col],
          walk_forward_efficiency: walk&.wfe, out_of_sample_sharpe: walk&.oos_stats&.sharpe }
      end

      def stats_hash(stats)
        { sharpe: stats.sharpe, total_return: stats.total_return, annual_return: stats.annual_return,
          max_drawdown: stats.max_drawdown }
      end

      def header(evaluation)
        test = evaluation.backtest
        "# #{evaluation.name}#{" on #{evaluation.symbol}" if evaluation.symbol}\n\n" \
          "#{period(test.bars)} | #{params(evaluation)} | cost #{pct(test.fee, 2)} per side | fills at the next open"
      end

      # "first to last (n bars)"
      def period(bars)
        dates = bars.dates
        "#{dates.first} to #{dates.last} (#{bars.size} bars)"
      end

      # "fast=20, slow=60"
      def params(evaluation)
        evaluation.axes.map(&:name).zip(evaluation.current).map { |name, value| "#{name}=#{value}" }.join(', ')
      end

      # The benchmark comparison always comes first.
      def headline(test)
        ours   = test.stats
        theirs = test.benchmark
        verb   = ours.total_return >= theirs.total_return ? 'beat' : 'trailed'
        "The strategy returned #{pct(ours.total_return)} and #{verb} buy-and-hold's #{pct(theirs.total_return)} " \
          "(Sharpe #{num(ours.sharpe)} vs #{num(theirs.sharpe)}, " \
          "max drawdown #{pct(ours.max_drawdown)} vs #{pct(theirs.max_drawdown)})."
      end

      def verdict_section(evaluation)
        lines = evaluation.checks.map { |c| "- **#{ICONS.fetch(c.level)}** #{c.message}" }
        "## Verdict: #{VERDICTS.fetch(evaluation.verdict)}\n\n#{lines.join("\n")}"
      end

      def performance(test)
        rows = [['Total return', :total_return, :pct], ['Annual return', :annual_return, :pct],
                ['Sharpe', :sharpe, :num], ['Sortino', :sortino, :num], ['Omega', :omega, :num],
                ['Max drawdown', :max_drawdown, :pct]].map do |label, field, style|
          [label, send(style, test.stats.public_send(field)), send(style, test.benchmark.public_send(field))]
        end
        "## Performance\n\n#{table(['Metric', 'Strategy', 'Buy & hold'], rows)}"
      end

      def trades(test)
        stats = test.trade_stats
        rows  = [['Trades', stats.count], ['Win rate', pct(stats.win_rate)], ['Profit factor', num(stats.profit_factor)],
                 ['Average win', pct(stats.average_win, 2)], ['Average loss', pct(stats.average_loss, 2)],
                 ['Average bars held', num(stats.average_bars, 1)], ['Time in market', pct(stats.exposure)],
                 ['Turnover per year', "#{num(stats.turnover, 1)}x"], ['Total cost paid', pct(test.total_fees, 2)]]
        "## Trades\n\n#{table(%w[Metric Value], rows)}"
      end

      def validation(evaluation)
        mcpt = evaluation.mcpt
        scan = evaluation.scan
        rows = [['Look-ahead test', evaluation.lookahead.verdict.to_s],
                ['Permutation test p-value', mcpt.valid? ? "#{num(mcpt.p_value, 3)} (n=#{mcpt.permutations})" : 'n/a']]
        rows += scan_rows(scan, evaluation.current) if scan
        "## Validation\n\n#{table(%w[Test Result], rows)}"
      end

      def scan_rows(scan, current)
        [['Combinations tested', scan.cells_tested],
         ['Plateau pick', "[#{scan.best_row}, #{scan.best_col}] (neighbourhood Sharpe #{num(scan.plateau_sharpe)})"],
         ['Best single cell', "Sharpe #{num(scan.peak_sharpe)} (robustness #{num(scan.peak_robustness)})"],
         ['Current parameters', "#{current.inspect} Sharpe #{num(scan.sharpe_at(*current))}"]]
      end

      def walk_forward(result)
        return nil if result.nil?

        stats = result.oos_stats
        intro = "Train #{result.lookback_days} days, re-pick every #{result.step_days} days, #{result.runs.size} runs. " \
                "Out-of-sample: return #{pct(stats.total_return)}, Sharpe #{num(stats.sharpe)}, " \
                "max drawdown #{pct(stats.max_drawdown)}, #{result.oos_trades} trades. " \
                "In-sample Sharpe #{num(result.is_sharpe)}; efficiency #{num(result.wfe)}; " \
                "#{pct(result.profitable_ratio)} of test windows profitable; " \
                "#{result.distinct_params} distinct parameter picks."
        "## Walk-forward (out of sample)\n\n#{intro}\n\n" \
          '_Walk-forward measures whether re-optimising would have worked; it does not hand you parameters to adopt._'
      end

      def sensitivity(result)
        delays = result.delays.map { |bars, cell| ["#{bars} bar delay", num(cell.sharpe), pct(cell.annual_return), pct(cell.max_drawdown)] }
        fees   = result.fees.map do |extra, cell|
          ["cost +#{pct(extra, 2)}", num(cell.sharpe), pct(cell.annual_return), pct(cell.max_drawdown)]
        end
        "## Execution sensitivity\n\n#{table(['Scenario', 'Sharpe', 'Annual return', 'Max drawdown'], delays + fees)}\n\n" \
          "Breakeven cost: #{pct(result.breakeven_fee, 3)} per side. Turnover: #{num(result.turnover_per_year, 1)}x per year."
      end

      def regimes(buckets)
        return nil if buckets.empty?

        rows = buckets.map do |b|
          [b.group, b.label, pct(b.annual_return), pct(b.annual_volatility), num(b.sharpe), pct(b.max_drawdown), pct(b.time_share)]
        end
        "## Where the return came from\n\n#{table(['Group', 'Regime', 'Annual return', 'Volatility', 'Sharpe', 'Max drawdown', 'Time'],
                                                  rows)}"
      end

      def notes(list)
        list.empty? ? nil : "## Notes\n\n#{list.map { |note| "- #{note}" }.join("\n")}"
      end

      def table(headings, rows)
        lines = ["| #{headings.join(' | ')} |", "|#{headings.map { ' --- ' }.join('|')}|"]
        (lines + rows.map { |row| "| #{row.join(' | ')} |" }).join("\n")
      end

      def pct(value, digits = 1)
        value.nil? ? 'n/a' : format("%.#{digits}f%%", value * 100)
      end

      def num(value, digits = 2)
        return 'n/a' if value.nil?
        return 'inf' if value.respond_to?(:infinite?) && value.infinite?

        format("%.#{digits}f", value)
      end
    end
  end
end
