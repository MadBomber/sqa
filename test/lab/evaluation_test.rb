# frozen_string_literal: true

require_relative 'lab_helper'

class LabEvaluationTest < Minitest::Test
  ROWS = { name: 'fast', values: [5, 10, 20] }.freeze
  COLS = { name: 'slow', values: [40, 60, 80] }.freeze

  def self.bars = @bars ||= LabFixtures.trending_bars(900)

  def self.evaluation
    @evaluation ||= SQA::Lab.evaluate(bars, signal: LabFixtures.sma_signal, current: [10, 60], rows: ROWS, cols: COLS,
                                            warmup: 80, name: 'SMA cross', symbol: 'TEST', mcpt_n: 100)
  end

  def evaluation = self.class.evaluation

  def test_runs_every_stage
    assert evaluation.lookahead.pass?
    assert_equal 100, evaluation.mcpt.permutations
    assert_kind_of SQA::Lab::ParamScan::Result, evaluation.scan
    assert_kind_of SQA::Lab::WalkForward::Result, evaluation.walk_forward
    refute_empty evaluation.regimes
    assert_includes %i[pass caution fail], evaluation.verdict
  end

  def test_report_leads_with_the_benchmark_comparison
    lines = evaluation.to_markdown.split("\n").reject(&:empty?)

    assert_equal '# SMA cross on TEST', lines[0]
    assert_match(/fast=10, slow=60/, lines[1])
    assert_match(/buy-and-hold/, lines[2])
    assert_match(/## Verdict/, evaluation.to_markdown)
    assert_match(/not investment advice/, lines.last)
  end

  def test_summary_is_json_safe
    summary = evaluation.to_h

    assert_equal 'TEST', summary[:symbol]
    assert_equal evaluation.verdict, summary[:verdict]
    assert_kind_of String, JSON.generate(summary.except(:strategy, :buy_and_hold))
    assert(summary[:checks].all? { |check| check.key?(:level) })
  end

  def test_lookahead_fails_the_verdict
    peek = lambda do |bars, _fast, _slow|
      closes = bars.closes
      closes.each_index.map { |i| closes[i + 1] && closes[i + 1] > closes[i] ? 1.0 : 0.0 }
    end
    result = SQA::Lab.evaluate(self.class.bars, signal: peek, current: [10, 60], rows: ROWS, cols: COLS, mcpt_n: 50)

    assert_equal :fail, result.verdict
    assert_match(/LOOK-AHEAD/, result.to_markdown)
  end

  def test_short_history_skips_walk_forward_with_a_note
    result = SQA::Lab.evaluate(LabFixtures.trending_bars(150), signal: LabFixtures.sma_signal, current: [5, 20],
                                                                rows: { name: 'fast', values: [5, 10] },
                                                                cols: { name: 'slow', values: [20, 30] }, mcpt_n: 50)

    assert_nil result.walk_forward
    assert_match(/walk-forward skipped/, result.notes.join)
    assert_includes result.checks.map(&:id), :walk_forward
  end

  def test_axis_from_range_keeps_current_and_respects_floor
    axis = SQA::Lab::Axis.from({ name: :fast, lo: 1, hi: 30, integer: true }, 3)

    assert_includes axis.values, 3
    assert_operator axis.values.min, :>=, 1
    assert_equal 'fast', axis.name
    assert_equal 200, SQA::Lab.default_warmup([axis, SQA::Lab::Axis.from({ name: 's', values: [50, 200] }, 50)],
                                              [{ integer: true }, { integer: true }])
  end
end

class LabQualityTest < Minitest::Test
  Quality = SQA::Lab::Quality

  def test_verdict_is_the_worst_level
    pass = Quality.check(:a, :pass, 'ok')
    warn = Quality.check(:b, :warn, 'hmm')
    fail = Quality.check(:c, :fail, 'no')

    assert_equal :pass, Quality.verdict([pass])
    assert_equal :caution, Quality.verdict([pass, warn])
    assert_equal :fail, Quality.verdict([warn, fail])
    assert warn.problem?
  end

  def test_trade_count_and_cost_gates
    bars = LabFixtures.simple_bars([[100, 100], [100, 105], [105, 100], [100, 100]])
    quiet = SQA::Lab::Backtest.run(bars, [0, 0, 0, 0])
    once  = SQA::Lab::Backtest.run(bars, [1, 0, 0, 0], fee: 0)

    assert_equal :fail, Quality.trades(quiet).level
    assert_equal :warn, Quality.trades(once).level
    assert_equal :warn, Quality.costs(once).level
    assert_equal :pass, Quality.costs(quiet).level
    assert_equal :pass, Quality.benchmark(once).level
    assert_equal :warn, Quality.benchmark(quiet).level
  end

  def test_walk_forward_and_plateau_gates_handle_missing_results
    assert_equal :warn, Quality.walk_forward(nil).level
    assert_equal :warn, Quality.plateau(nil, [1, 2]).level
  end
end
