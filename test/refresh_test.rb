# test/refresh_test.rb
# frozen_string_literal: true

require_relative 'test_helper'

class RefreshTest < Minitest::Test
  SESSION = Date.new(2026, 12, 18)

  # Stands in for SQA::Store::Market so the tests never touch sqa.db:
  # ticker => sorted list of bar dates.
  class FakeMarket
    attr_reader :bars, :checked

    def initialize(bars)
      @bars    = bars
      @checked = []
    end

    def stock_tickers = bars.keys.sort

    def last_price_date(ticker) = bars.fetch(ticker, []).last

    def price_count(ticker) = bars.fetch(ticker, []).size

    def save_prices(ticker, rows)
      bars[ticker] = (bars.fetch(ticker, []) | rows.map { it['timestamp'] }).sort
    end

    def record_price_check(ticker) = checked << ticker
  end

  Frame = Struct.new(:rows) do
    def to_aofh = rows.map { { 'timestamp' => it } }
  end

  # Stands in for one price source: answers each ticker with the dates
  # scripted for it, or raises the exception scripted for it, and logs
  # every ticker it was asked about.
  class FakeSource
    attr_reader :asked, :batches

    def initialize(script = {}, error = nil)
      @script  = script
      @error   = error
      @asked   = []
      @batches = []
    end

    # Like SQA::DataFrame::Alpaca.recent_many: a frame for each scripted
    # ticker, nothing for the rest; raises error when given one.
    def recent_many(tickers, from_date:)
      batches << [tickers, from_date.to_s]
      raise @error if @error

      tickers.filter_map do |ticker|
        dates = @script[ticker]
        [ticker, Frame.new(dates.select { it > from_date.to_s })] if dates.is_a?(Array)
      end.to_h
    end

    def recent(ticker, from_date:)
      asked << ticker
      answer = @script.fetch(ticker, [])
      raise answer if answer.is_a?(Exception)

      Frame.new(answer.select { it > from_date.to_s })
    end
  end

  # Stands in for SQA::Stock on a first download.
  class FakeStock
    class << self
      attr_accessor :market, :queued, :built
    end

    def initialize(ticker:, source:)
      self.class.built << [ticker, source]
      update = self.class.queued.fetch(ticker, [])
      raise update if update.is_a?(Exception)

      self.class.market.bars[ticker] = update
    end
  end

  STALE = %w[2026-12-15 2026-12-16].freeze

  # The rotation tests deal to three sources unless told otherwise.
  ROTATION = %i[yahoo_finance fmp alpha_vantage].freeze

  SYMBOL_402 = "FMP HTTP 402: Premium Query Parameter: 'Special Endpoint : This value set for 'symbol' is not available"

  def setup
    @market          = FakeMarket.new('aapl' => STALE.dup, 'amd' => STALE.dup, 'ibm' => STALE.dup,
                                      'spy' => %w[2026-12-18])
    @alpaca          = FakeSource.new
    @yahoo           = FakeSource.new
    @fmp             = FakeSource.new
    @alpha           = FakeSource.new
    @dropped         = []
    FakeStock.market = @market
    FakeStock.queued = {}
    FakeStock.built  = []
  end

  def use_sources(yahoo: @yahoo, fmp: @fmp, alpha: @alpha)
    @yahoo = yahoo
    @fmp   = fmp
    @alpha = alpha
  end

  def fakes
    { market: @market, stock_class: FakeStock, session: SESSION,
      source_classes: { alpaca: @alpaca, yahoo_finance: @yahoo, fmp: @fmp, alpha_vantage: @alpha } }
  end

  # The default refresh: Alpaca batches.
  def batches(**) = SQA::Refresh.new(**fakes, **)

  # A refresh rotating through the sources, recording each drop.
  def refresher(**)
    SQA::Refresh::Rotating.new(**fakes, sources: ROTATION, on_drop: ->(source, error) { @dropped << [source, error.message] }, **)
  end

  def limit_error = ApiError.new('FMP: Limit Reach . Please upgrade your plan')

  def symbol_error = ApiError.new(SYMBOL_402)

  # --- options

  def test_tickers_are_lower_cased_once_each
    assert_equal %w[nvda amd], batches(tickers: ['NVDA', 'amd', ' nvda ']).tickers
  end

  def test_no_tickers_means_every_stored_stock
    assert_equal %w[aapl amd ibm spy], batches.tickers
    assert_equal %w[aapl amd ibm spy], batches(tickers: []).tickers
  end

  def test_sources_accept_strings_in_any_case
    assert_equal %i[fmp yahoo_finance], refresher(sources: %w[FMP yahoo_finance]).sources
  end

  def test_an_unknown_source_is_refused
    error = assert_raises(ArgumentError) { refresher(sources: %w[fmp stooq]) }
    assert_match(/unknown source stooq/, error.message)
  end

  def test_via_names_how_the_run_fetches
    assert_equal 'alpaca in batches', batches.via
    assert_equal 'yahoo_finance, fmp, alpha_vantage in rotation', refresher.via
  end

  def test_the_status_of_an_answer
    assert_equal :downloaded, SQA::Refresh.status(nil, 5)
    assert_equal :updated, SQA::Refresh.status('2026-12-16', 2)
    assert_equal :no_new_bars, SQA::Refresh.status('2026-12-16', 0)
  end

  # --- rotation through the sources

  def test_tickers_are_dealt_to_the_sources_in_turn
    run = refresher
    %w[aapl amd ibm].each { run.refresh_one(it) }

    assert_equal [%w[aapl], %w[amd], %w[ibm]], [@yahoo.asked, @fmp.asked, @alpha.asked]
  end

  def test_a_current_ticker_asks_no_one_and_keeps_the_rotation_where_it_was
    run     = refresher
    outcome = run.refresh_one('spy')
    run.refresh_one('aapl')

    assert_equal :current, outcome.status
    assert_equal 'current (2026-12-18)', outcome.summary
    assert_equal %w[aapl], @yahoo.asked
  end

  def test_new_bars_are_saved_and_the_check_recorded
    use_sources(yahoo: FakeSource.new('aapl' => %w[2026-12-16 2026-12-17 2026-12-18]))
    outcome = refresher.refresh_one('aapl')

    assert_equal :updated, outcome.status
    assert_equal 2, outcome.added
    assert_equal '2026-12-16 -> 2026-12-18 (+2 bars) via yahoo_finance', outcome.summary
    assert_equal %w[aapl], @market.checked
  end

  def test_an_answer_with_nothing_newer_is_reported_stale
    outcome = refresher.refresh_one('aapl')

    assert_equal :no_new_bars, outcome.status
    assert_equal 'STALE since 2026-12-16: yahoo_finance had no newer bars', outcome.summary
  end

  def test_a_ticker_one_source_cannot_serve_moves_on_without_dropping_it
    use_sources(fmp: FakeSource.new('amd' => symbol_error), alpha: FakeSource.new('amd' => %w[2026-12-17]))
    run = refresher
    run.refresh_one('aapl') # yahoo's turn
    outcome = run.refresh_one('amd')

    assert_equal :updated, outcome.status
    assert_equal :alpha_vantage, outcome.source
    assert_equal [:fmp], outcome.errors.map(&:first)
    assert_equal ROTATION, run.live_sources
    assert_empty @dropped
  end

  def test_a_quota_error_drops_the_source_for_the_rest_of_the_run
    use_sources(yahoo: FakeSource.new('aapl' => limit_error))
    run = refresher
    %w[aapl amd ibm].each { run.refresh_one(it) }

    assert_equal %i[fmp alpha_vantage], run.live_sources
    assert_equal %w[aapl], @yahoo.asked
    assert_equal %w[aapl amd], @fmp.asked # aapl fell through to fmp; amd is fmp's turn
    assert_equal %w[ibm], @alpha.asked
    assert_equal [[:yahoo_finance, 'FMP: Limit Reach . Please upgrade your plan']], @dropped
  end

  def test_every_source_failing_reports_each_error
    use_sources(yahoo: FakeSource.new('aapl' => symbol_error), fmp: FakeSource.new('aapl' => symbol_error),
                alpha: FakeSource.new('aapl' => RuntimeError.new('boom')))
    outcome = refresher.refresh_one('aapl')

    assert_equal :failed, outcome.status
    assert_match(/\AFAILED, stale since 2026-12-16 -- yahoo_finance: FMP HTTP 402/, outcome.summary)
    assert_match(/alpha_vantage: boom\z/, outcome.summary)
  end

  def test_with_every_source_dropped_nothing_more_is_asked
    use_sources(fmp: FakeSource.new('aapl' => limit_error))
    run = refresher(sources: %w[fmp])
    run.refresh_one('aapl')
    outcome = run.refresh_one('amd')

    assert_equal :no_sources, outcome.status
    assert_equal 'STALE since 2026-12-16: no sources left', outcome.summary
    assert_equal %w[aapl], @fmp.asked
  end

  # --- first downloads

  def test_a_new_ticker_is_downloaded_with_stock_from_its_own_source_only
    FakeStock.queued = { 'nvda' => %w[2026-12-17 2026-12-18] }
    outcome = refresher.refresh_one('nvda')

    assert_equal [['nvda', :yahoo_finance]], FakeStock.built
    assert_equal 'downloaded 2 bars through 2026-12-18', outcome.summary
  end

  def test_a_failed_first_download_drops_no_source
    FakeStock.queued = { 'nope' => SQA::DataFetchError.new('every source failed -- yahoo: rate limit') }
    run     = refresher
    outcome = run.refresh_one('nope')

    assert_equal :failed, outcome.status
    assert_match(/\AFAILED, no prices yet -- yahoo_finance: every source failed/, outcome.summary)
    assert_equal 1, FakeStock.built.size
    assert_equal ROTATION, run.live_sources
  end

  def test_a_new_ticker_with_no_sources_left_says_it_has_no_prices
    use_sources(fmp: FakeSource.new('aapl' => limit_error))
    run = refresher(sources: %w[fmp])
    run.refresh_one('aapl')

    assert_equal 'NO PRICES yet: no sources left', run.refresh_one('nvda').summary
    assert_empty FakeStock.built
  end

  # --- error sorting

  def test_quota_and_rate_limit_errors_are_source_wide
    assert SQA::Refresh.source_wide?(RateLimitError.new('Yahoo Finance HTTP 429 Too Many Requests'))
    assert SQA::Refresh.source_wide?(limit_error)
    assert SQA::Refresh.source_wide?(ApiError.new('Please consider spreading out your free API requests'))
    assert SQA::Refresh.source_wide?(ApiError.new('Thank you for using Alpha Vantage! This is a premium endpoint.'))
    assert SQA::Refresh.source_wide?(SQA::ConfigurationError.new('FMP API key not set'))
  end

  def test_symbol_level_errors_are_not_source_wide
    refute SQA::Refresh.source_wide?(symbol_error)
    refute SQA::Refresh.source_wide?(ApiError.new('FMP returned no rows for et'))
    refute SQA::Refresh.source_wide?(ApiError.new('Invalid API call. Please retry'))
  end

  def test_clip_squeezes_a_message_onto_one_short_line
    assert_equal 'a b', SQA::Refresh.clip("a\n   b")
    assert_equal 70, SQA::Refresh.clip('x' * 200).size
  end

  def test_a_known_adapter_is_its_sqa_class
    assert_equal SQA::DataFrame::Fmp, SQA::Refresh.adapter(:fmp)
  end

  # --- the whole run

  def test_a_rotation_yields_each_outcome_as_it_finishes_and_tallies_the_sources_left
    use_sources(yahoo: FakeSource.new('aapl' => limit_error), fmp: FakeSource.new('aapl' => %w[2026-12-18]))
    run      = refresher
    yielded  = []
    outcomes = run.run { yielded << [it.ticker, @dropped.size] }

    assert_equal %w[aapl amd ibm spy], outcomes.map(&:ticker)
    assert_equal [['aapl', 1], ['amd', 1], ['ibm', 1], ['spy', 1]], yielded
    assert_equal '2026-12-16 -> 2026-12-18 (+1 bars) via fmp', outcomes.first.summary
    assert_match(/Sources still in the rotation: fmp, alpha_vantage\.\z/, run.tally(outcomes))
  end

  # --- the default run: Alpaca batches

  def test_by_default_stale_tickers_sharing_a_date_go_to_alpaca_in_one_call
    @alpaca  = FakeSource.new('aapl' => %w[2026-12-17 2026-12-18], 'amd' => %w[2026-12-17])
    yielded  = []
    run      = batches
    outcomes = run.run { yielded << it }

    assert_equal [[%w[aapl amd ibm], '2026-12-16']], @alpaca.batches
    assert_equal %i[updated updated no_new_bars current], outcomes.map(&:status)
    assert_equal outcomes, yielded
    assert_equal %w[aapl amd ibm], @market.checked
    assert_empty @yahoo.asked + @fmp.asked + @alpha.asked
    assert_equal 'updated 2, no new bars 1, current 1.', run.tally(outcomes)
    refute_respond_to run, :live_sources
  end

  def test_tickers_stale_since_different_days_get_a_call_each
    @market.bars['ibm'] = %w[2026-12-11]
    batches.run

    assert_equal [[%w[aapl amd], '2026-12-16'], [%w[ibm], '2026-12-11']], @alpaca.batches
  end

  def test_a_failed_batch_fails_each_of_its_tickers_with_the_error
    @alpaca  = FakeSource.new({}, RateLimitError.new('Alpaca HTTP 429 Too Many Requests'))
    outcomes = batches.run

    assert_equal %i[failed failed failed current], outcomes.map(&:status)
    assert_match(/FAILED, stale since 2026-12-16 -- alpaca: Alpaca HTTP 429/, outcomes.first.summary)
    assert_empty @market.checked
  end

  def test_by_default_a_new_ticker_is_downloaded_from_alpaca
    FakeStock.queued = { 'nvda' => %w[2026-12-17 2026-12-18] }
    outcomes = batches(tickers: %w[nvda aapl]).run

    assert_equal [['nvda', :alpaca]], FakeStock.built
    assert_equal %w[nvda aapl], outcomes.map(&:ticker)
    assert_equal :downloaded, outcomes.first.status
  end

  def test_an_empty_store_refreshes_nothing
    assert_empty SQA::Refresh.new(market: FakeMarket.new({}), stock_class: FakeStock, session: SESSION).run
  end
end

class RefreshRotationTest < Minitest::Test
  SOURCES = %i[yahoo_finance fmp alpha_vantage].freeze

  def test_each_call_starts_one_source_further_on
    rotation = SQA::Refresh::Rotation.new(SOURCES)

    assert_equal SOURCES, rotation.next_order
    assert_equal %i[fmp alpha_vantage yahoo_finance], rotation.next_order
    assert_equal %i[alpha_vantage yahoo_finance fmp], rotation.next_order
    assert_equal SOURCES, rotation.next_order
  end

  def test_dropping_the_upcoming_source_moves_on_to_the_one_after
    rotation = SQA::Refresh::Rotation.new(SOURCES)
    rotation.next_order # yahoo; fmp is next
    rotation.drop(:fmp)

    assert_equal %i[alpha_vantage yahoo_finance], rotation.next_order
  end

  def test_dropping_an_earlier_source_keeps_the_upcoming_one
    rotation = SQA::Refresh::Rotation.new(SOURCES)
    rotation.next_order # yahoo
    rotation.next_order # fmp; alpha_vantage is next
    rotation.drop(:yahoo_finance)

    assert_equal %i[alpha_vantage fmp], rotation.next_order
  end

  def test_dropping_the_last_source_in_line_wraps_around
    rotation = SQA::Refresh::Rotation.new(SOURCES)
    2.times { rotation.next_order } # alpha_vantage is next
    rotation.drop(:alpha_vantage)

    assert_equal %i[yahoo_finance fmp], rotation.next_order
  end

  def test_once_everything_is_dropped_there_is_nothing_to_try
    rotation = SQA::Refresh::Rotation.new(%i[fmp])
    rotation.drop(:fmp)
    rotation.drop(:fmp)

    assert_empty rotation
    assert_empty rotation.next_order
  end
end
