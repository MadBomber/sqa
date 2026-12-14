# test/store/portfolio_values_test.rb
#
# The value objects and pure helpers behind SQA::Store::Portfolio, each
# exercised without a database.

require_relative '../test_helper'

class StorePortfolioValuesTest < Minitest::Test
  P = SQA::Store::Portfolio

  def fill(action, shares, price, date: '2024-01-02')
    P::Fill.new(ticker: 'aapl', action:, shares:, price:, total: shares * price, date:)
  end

  def holding(shares, total_cost)
    P::Holding.new(ticker: 'aapl', shares:, avg_cost: total_cost / shares,
                   total_cost:, opened_on: '2024-01-01')
  end

  # -- Holding / Fill ---------------------------------------------------------

  def test_holding_values_are_in_column_order
    assert_equal ['aapl', 10.0, 15.0, 150.0, '2024-01-01'], holding(10.0, 150.0).values
  end

  def test_holding_add_averages_cost
    result = holding(10.0, 100.0).add(fill('buy', 10.0, 30.0))
    assert_in_delta 20.0, result.shares
    assert_in_delta 400.0, result.total_cost
    assert_in_delta 20.0, result.avg_cost
  end

  def test_holding_reduce_by
    assert_nil holding(10.0, 100.0).reduce_by(10.0)
    assert_in_delta 40.0, holding(10.0, 100.0).reduce_by(6.0).total_cost
    assert_raises(SQA::BadParameterError) { holding(10.0, 100.0).reduce_by(11.0) }
  end

  def test_fill_from_row_and_sale
    row = { 'ticker' => 'ko', 'action' => 'sell', 'shares' => 2.0, 'price' => 3.0, 'total' => 6.0, 'traded_on' => '2024-02-01' }
    result = P::Fill.from_row(row)
    assert_equal '2024-02-01', result.date
    assert_predicate result, :sale?
    refute_predicate fill('buy', 1.0, 1.0), :sale?
  end

  def test_fill_cash_delta_by_action
    assert_in_delta(-101.0, fill('buy', 10.0, 10.0).cash_delta(1.0))
    assert_in_delta 99.0, fill('sell', 10.0, 10.0).cash_delta(1.0)
    assert_in_delta 0.0, fill('open', 10.0, 10.0).cash_delta(1.0)
  end

  def test_fill_increase_and_reduce
    assert_in_delta 150.0, fill('buy', 10.0, 15.0).increase(nil).total_cost
    assert_raises(SQA::BadParameterError) { fill('sell', 1.0, 1.0).reduce(nil) }
  end

  # -- TradeRequest -----------------------------------------------------------

  def request(**overrides)
    P::TradeRequest.new(ticker: ' AAPL ', action: :buy, shares: '10', price: 15, **overrides)
  end

  def test_trade_request_normalizes
    trade = request
    assert_equal 'aapl', trade.ticker
    assert_equal 'buy', trade.action
    assert_in_delta 10.0, trade.shares
    assert_in_delta 150.0, trade.total
  end

  def test_trade_request_validate
    trade = request
    assert_same trade, trade.validate!
    assert_raises(SQA::BadParameterError) { request(action: 'short').validate! }
    assert_raises(SQA::BadParameterError) { request(shares: 0).validate! }
    assert_raises(SQA::BadParameterError) { request(price: -1).validate! }
  end

  def test_trade_request_rejects_unknown_keywords
    assert_raises(ArgumentError) { request(bogus: 1) }
    assert_raises(ArgumentError) { P::TradeRequest.new(ticker: 'a', action: 'buy', shares: 1) }
  end

  def test_trade_request_fee_and_row_values
    assert_in_delta 2.5, request.fee(2.5)
    assert_in_delta 1.0, request(commission: 1.0).fee(2.5)
    assert_equal ['aapl', 'buy', 10.0, 15.0, 150.0, 1.0, '2024-03-01', 'n'],
                 request(traded_on: '2024-03-01', note: 'n').row_values(1.0)
  end

  def test_trade_request_check_kind
    watchlist = { 'kind' => 'watchlist', 'name' => 'W' }
    assert_raises(SQA::BadParameterError) { request.check_kind!(watchlist) }
    assert_nil request(action: 'open').check_kind!(watchlist)
    assert_nil request.check_kind!({ 'kind' => 'real' })
  end

  # -- NewPortfolio -----------------------------------------------------------

  def test_new_portfolio_row_values_zero_watchlist_cash
    plan = P::NewPortfolio.new(name: 'W', kind: 'watchlist', initial_cash: 500, opened_on: '2024-01-01')
    assert_equal ['W', 'watchlist', nil, nil, 'USD', 0.0, 0.0, 0.0, '2024-01-01', 'now', 'now'], plan.row_values('now')
    assert_predicate plan, :watchlist?
  end

  def test_new_portfolio_copy_of_applies_overrides_and_drops_foreign_broker
    record = { 'name' => 'Src', 'kind' => 'real', 'initial_cash' => 10.0, 'commission' => 1.0,
               'description' => 'd', 'broker' => 'B', 'currency' => nil, 'opened_on' => '2024-01-01' }
    assert_equal 'B', P::NewPortfolio.copy_of(record).broker
    assert_equal 'USD', P::NewPortfolio.copy_of(record).currency

    copy = P::NewPortfolio.copy_of(record, name: 'Copy', kind: 'simulated')
    assert_equal 'Copy', copy.name
    assert_nil copy.broker
  end

  # -- KindChange / CopyMode --------------------------------------------------

  def test_kind_change_into_watchlist
    assert_predicate P::KindChange.new(name: 'x', from: 'real', to: 'watchlist'), :into_watchlist?
    refute_predicate P::KindChange.new(name: 'x', from: 'watchlist', to: 'watchlist'), :into_watchlist?
    refute_predicate P::KindChange.new(name: 'x', from: 'real', to: 'simulated'), :into_watchlist?
    assert_match(/copy_portfolio\(7/, P::KindChange.new(name: 'x', from: 'real', to: 'watchlist').refusal(7, 3))
  end

  def test_copy_mode
    assert_equal :positions, P::CopyMode.new(kind: 'watchlist', history: nil).mode
    assert_equal :positions, P::CopyMode.new(kind: 'real', history: nil).mode
    assert_equal :trades,    P::CopyMode.new(kind: 'simulated', history: nil).mode
    assert_equal :trades,    P::CopyMode.new(kind: 'real', history: 'trades').mode
    assert_raises(SQA::BadParameterError) { P::CopyMode.new(kind: 'watchlist', history: :trades).mode }
    assert_raises(SQA::BadParameterError) { P::CopyMode.new(kind: 'real', history: :bogus).mode }
  end

  # -- Rules / Rows -----------------------------------------------------------

  def test_rules
    assert_nil P::Rules.kind_error(:real)
    assert_match(/Unknown portfolio kind/, P::Rules.kind_error('nope'))
    assert_nil P::Rules.action_error('open')
    assert_equal 'Cannot edit cash', P::Rules.edit_error(%i[name cash])
    assert_equal ['name = ?, opened_on = ?', %w[N 2024-01-02]],
                 P::Rules.assignments(name: 'N', opened_on: Date.new(2024, 1, 2))
  end

  def test_export_problem
    good = { 'format' => P::EXPORT_FORMAT, 'version' => 1, 'portfolio' => { 'name' => 'x' } }
    assert_nil P::Rules.export_problem(good)
    assert_match(/Not an SQA portfolio export/, P::Rules.export_problem([]))
    assert_match(/Unsupported export version/, P::Rules.export_problem(good.merge('version' => 9)))
    assert_match(/no 'portfolio' section/, P::Rules.export_problem(good.merge('portfolio' => nil)))
    assert_match(/has no name/, P::Rules.export_problem(good.merge('portfolio' => {})))
  end

  def test_rows_trade_opening_valuation
    row = { 'ticker' => 'ko', 'action' => 'buy', 'shares' => 1.0, 'price' => 2.0, 'commission' => 0.5,
            'traded_on' => '2024-01-02', 'note' => nil, 'id' => 9 }
    assert_equal({ ticker: 'ko', action: 'buy', shares: 1.0, price: 2.0, commission: 0.5, traded_on: '2024-01-02', note: nil },
                 P::Rows.trade(row))

    held = { 'ticker' => 'ko', 'shares' => 3.0, 'avg_cost' => 4.0, 'opened_on' => '2024-01-01' }
    assert_equal({ ticker: 'ko', action: 'open', shares: 3.0, price: 4.0, traded_on: '2024-01-01', note: 'n' },
                 P::Rows.opening(held, note: 'n'))
    assert_equal({ cash: 1, positions_value: 2, valued_on: 'd' },
                 P::Rows.valuation({ 'cash' => 1, 'positions_value' => 2, 'valued_on' => 'd' }))
  end

  def test_rows_imported_trades_depends_on_kind
    document = { 'positions' => [{ 'ticker' => 'ko', 'shares' => 1.0, 'avg_cost' => 2.0, 'opened_on' => 'd' }],
                 'trades' => [] }
    watchlist = P::NewPortfolio.new(name: 'w', kind: 'watchlist')
    simulated = P::NewPortfolio.new(name: 's', kind: 'simulated')
    assert_equal 'open', P::Rows.imported_trades(document, watchlist).first[:action]
    assert_empty P::Rows.imported_trades(document, simulated)
  end

  def test_rows_memory_trades_prefers_trade_history
    portfolio = SQA::Portfolio.new(initial_cash: 1_000.0)
    portfolio.positions['ko'] = SQA::Portfolio::Position.new('ko', 2.0, 5.0, 10.0)
    assert_equal [{ ticker: 'ko', action: 'open', shares: 2.0, price: 5.0 }], P::Rows.memory_trades(portfolio)
  end
end
