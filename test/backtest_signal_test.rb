# frozen_string_literal: true

require_relative 'test_helper'

# Unit tests for SQA::Backtest signal handling; no stock data needed.
class BacktestSignalTest < Minitest::Test
  # A strategy whose #execute returns a bare signal, as SQA::Strategy::KBS does.
  class SingleSignal
    def execute(_vector) = :buy
  end

  def backtest_with(strategy)
    SQA::Backtest.allocate.tap { |backtest| backtest.instance_variable_set(:@strategy, strategy) }
  end

  def test_primary_signal_takes_the_first_of_many
    assert_equal :sell, SQA::Backtest.allocate.send(:primary_signal, %i[sell buy])
  end

  def test_primary_signal_accepts_a_bare_signal
    assert_equal :buy, SQA::Backtest.allocate.send(:primary_signal, :buy)
  end

  def test_primary_signal_defaults_to_hold
    assert_equal :hold, SQA::Backtest.allocate.send(:primary_signal, [])
    assert_equal :hold, SQA::Backtest.allocate.send(:primary_signal, nil)
  end

  def test_generate_signal_with_a_strategy_returning_one_signal
    assert_equal :buy, backtest_with(SingleSignal.new).send(:generate_signal, [1.0, 2.0, 3.0])
  end
end
