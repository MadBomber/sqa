# frozen_string_literal: true

require_relative 'lab_helper'

class LabAllocatorTest < Minitest::Test
  Allocator = SQA::Lab::Allocator

  def setup
    rng = Random.new(11)
    @dates = LabFixtures.weekdays(260)
    @returns = {
      'steady' => Array.new(260) { 0.001 + (0.004 * (rng.rand - 0.5)) },
      'wild' => Array.new(260) { 0.001 + (0.04 * (rng.rand - 0.5)) },
      'loser' => Array.new(260) { -0.002 + (0.01 * (rng.rand - 0.5)) }
    }
  end

  def test_clean_sums_to_exactly_one_on_a_basis_point_grid
    weights = Allocator.clean({ 'a' => 1, 'b' => 1, 'c' => 1 }, %w[a b c])

    assert_in_delta 1.0, weights.values.sum, 1e-12
    assert_equal [0.3333, 0.3333, 0.3334], weights.values.sort
    assert_in_delta 0.0, Allocator.clean({ 'a' => 2 }, %w[a b])['b']
  end

  def test_clean_fails_loudly_on_bad_weights
    assert_raises(SQA::Lab::Error) { Allocator.clean({ 'a' => -1, 'b' => 2 }, %w[a b]) }
    assert_raises(SQA::Lab::Error) { Allocator.clean({ 'a' => 0, 'b' => 0 }, %w[a b]) }
    assert_raises(SQA::Lab::Error) { Allocator.clean({ 'z' => 1 }, %w[a b]) }
    assert_raises(SQA::Lab::Error) { Allocator.clean({ 'a' => Float::NAN }, %w[a]) }
  end

  def test_builtin_methods
    assert_equal [0.3333, 0.3333, 0.3334], Allocator.allocate(:equal, @returns).values.sort

    by_vol = Allocator.allocate(:inverse_vol, @returns)

    assert_operator by_vol['steady'], :>, by_vol['wild']

    by_sharpe = Allocator.allocate(:sharpe_weighted, @returns)

    assert_in_delta 0.0, by_sharpe['loser']
    assert_operator by_sharpe['steady'], :>, by_sharpe['wild']
    assert_raises(SQA::Lab::Error) { Allocator.allocate(:magic, @returns) }
  end

  def test_fitted_methods_fall_back_to_equal_weight
    losers = { 'a' => Array.new(20) { |i| -0.001 * (1 + (i % 3)) }, 'b' => Array.new(20) { |i| -0.002 * (1 + (i % 2)) } }

    assert_equal({ 'a' => 0.5, 'b' => 0.5 }, Allocator.allocate(:sharpe_weighted, losers))
    assert_equal({ 'a' => 0.5, 'b' => 0.5 }, Allocator.allocate(:inverse_vol, { 'a' => [0.0, 0.0], 'b' => [0.0, 0.0] }))
  end

  def test_custom_allocator_receives_the_window_and_lookback
    seen = nil
    custom = lambda do |returns, lookback|
      seen = [returns.values.first.size, lookback]
      { 'steady' => 3, 'wild' => 1 }
    end

    assert_equal({ 'steady' => 0.75, 'wild' => 0.25, 'loser' => 0.0 }, Allocator.allocate(custom, @returns, lookback: 60))
    assert_equal [260, 60], seen
  end

  def test_walk_forward_fits_only_on_the_past
    result = Allocator.walk_forward(@returns, @dates, allocator: :sharpe_weighted, lookback: 60, random_count: 40)

    assert_equal 200, result.returns.size
    assert_equal result.dates.first, @dates[60]
    assert_equal 200, result.weights_history.size
    assert_operator result.turnover_per_year, :>, 0.0
    assert_equal 40, result.random.count
    assert_equal :sharpe_weighted, result.allocator

    equal = Allocator.walk_forward(@returns, @dates, lookback: 60, random_count: 10)

    assert_in_delta 0.0, equal.turnover_per_year
  end

  def test_walk_forward_rejects_misaligned_or_short_history
    assert_raises(SQA::Lab::Error) { Allocator.walk_forward(@returns, @dates.first(100)) }
    assert_raises(SQA::Lab::Error) { Allocator.walk_forward(@returns, @dates, lookback: 400) }
  end
end

class LabPaperTest < Minitest::Test
  Paper = SQA::Lab::Paper

  def setup
    @dir = Dir.mktmpdir('sqa-paper')
    @account = Paper::Account.new(@dir, initial_cash: 10_000, fee: 0.001)
  end

  def teardown = FileUtils.remove_entry(@dir)

  def test_buy_then_sell_books_cash_cost_and_realized_pnl
    @account.order('AAPL', 10, price: 100.0)
    @account.order('AAPL', 10, price: 120.0)

    assert_in_delta 110.0, @account.positions['AAPL'][:cost]
    assert_in_delta 10_000 - 2200 - 2.2, @account.cash

    fill = @account.order('AAPL', -20, price: 130.0)

    assert_in_delta 400.0, fill.realized
    assert_empty @account.positions
    assert_in_delta 10_000 + 400 - 2.2 - 2.6, @account.cash
    assert_equal 'P00000003', fill.id
  end

  def test_equity_marks_positions_and_falls_back_to_cost
    @account.order(:MSFT, 5, price: 200.0)

    assert_in_delta 10_000 - 1.0, @account.equity
    assert_in_delta 10_000 - 1.0 + 50, @account.equity('MSFT' => 210.0)
  end

  def test_rejects_overdraft_short_sales_and_nonsense
    assert_raises(Paper::Rejected) { @account.order('AAPL', 1000, price: 100.0) }
    assert_raises(Paper::Rejected) { @account.order('AAPL', -1, price: 100.0) }
    assert_raises(Paper::Rejected) { @account.order('AAPL', 0, price: 100.0) }
    assert_empty @account.positions
    assert_includes @account.audit.entries.map { |e| e[:event] }, 'order_rejected'
  end

  def test_client_order_id_makes_a_retry_idempotent
    first  = @account.order('AAPL', 10, price: 100.0, client_order_id: 'abc')
    second = @account.order('AAPL', 10, price: 100.0, client_order_id: 'abc')

    assert_equal first, second
    assert_in_delta 10.0, @account.quantity('AAPL')
  end

  def test_ledger_survives_a_restart
    @account.order('AAPL', 10, price: 100.0, client_order_id: 'abc')
    reopened = Paper::Account.new(@dir)

    assert_in_delta 10.0, reopened.quantity('AAPL')
    assert_in_delta @account.cash, reopened.cash
    assert_equal 'P00000001', reopened.order('AAPL', 10, price: 100.0, client_order_id: 'abc').id
  end

  def test_halt_blocks_orders_until_a_named_human_resumes
    @account.guard.trip(reason: 'drawdown', source: 'agent')

    error = assert_raises(Paper::Halted) { @account.order('AAPL', 1, price: 100.0) }

    assert_match(/drawdown/, error.message)
    assert_raises(SQA::Lab::Error) { @account.guard.clear(confirmed_by: ' ') }
    assert_predicate @account.guard, :halted?

    @account.guard.clear(confirmed_by: 'Dewayne')

    refute_predicate @account.guard, :halted?
    assert_equal 'P00000001', @account.order('AAPL', 1, price: 100.0).id
    assert_equal(%w[halt_tripped order_attempt order_denied_halt halt_cleared order_attempt order_ok],
                 @account.audit.entries.map { |e| e[:event] })
  end

  def test_a_corrupt_halt_file_still_halts
    File.write(File.join(@dir, 'HALT'), 'not json')

    assert_predicate Paper::Guard.new(@dir), :halted?
    assert_nil Paper::Guard.new(@dir).reason
  end

  def test_flatten_trips_the_guard_and_closes_what_it_can_price
    @account.order('AAPL', 10, price: 100.0)
    @account.order('MSFT', 5, price: 200.0)
    fills = @account.flatten({ 'AAPL' => 110.0 }, reason: 'user asked', source: 'test')

    assert_equal ['AAPL'], fills.map(&:symbol)
    assert_equal ['MSFT'], @account.positions.keys
    assert_predicate @account.guard, :halted?
    assert_includes @account.audit.entries.map { |e| e[:event] }, 'flatten_unpriced'
  end

  def test_plan_skips_small_drift_and_closes_dropped_names
    prices = { 'AAPL' => 100.0, 'MSFT' => 200.0 }
    @account.rebalance({ 'AAPL' => 0.5, 'MSFT' => 0.4 }, prices)

    assert_in_delta 50.0, @account.quantity('AAPL'), 0.1
    assert_empty @account.plan({ 'AAPL' => 0.51, 'MSFT' => 0.4 }, prices)

    orders = @account.plan({ 'AAPL' => 0.7 }, prices)

    assert_equal %w[AAPL MSFT], orders.map { |o| o[:symbol] }.sort
    assert_in_delta(-@account.quantity('MSFT'), orders.find { |o| o[:symbol] == 'MSFT' }[:quantity])
  end

  def test_audit_never_raises_on_an_unwritable_path
    audit = Paper::Audit.new('/dev/null/nope/audit.jsonl')

    assert_equal 'x', audit.record(:x)[:event]
    assert_empty audit.entries
  end
end
