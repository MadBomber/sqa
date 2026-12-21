# frozen_string_literal: true

require_relative 'test_helper'

class WallStreetZenTest < Minitest::Test
  FIXTURE = File.read(File.join(__dir__, 'fixtures', 'wall_street_zen_page.html'))
  SEARCH  = '{"search":"exco","data":[{"id":4,"name":"Excon Corp","ticker":"EXCON","exchange":"NYSE","url":"/stocks/us/nyse/excon"},' \
            '{"id":42,"name":"Example Company Inc","ticker":"EXCO","exchange":"NASDAQ","url":"/stocks/us/nasdaq/exco"}],"errors":null}'
  NOW     = Time.new(2026, 12, 20, 9, 0, 0)

  Response = Struct.new(:status, :body)

  def setup
    SQA::WallStreetZen.reset!
  end

  def props
    SQA::WallStreetZen::Parser.props(FIXTURE, '/stocks/us/nasdaq/exco')
  end

  # A stand-in for .fetch: the search answer for the search path, the fixture
  # page for anything else; records each path asked for.
  def with_site(paths = [], &)
    fetch = lambda do |path, **|
      paths << path
      path.start_with?(SQA::WallStreetZen::SEARCH_PATH) ? SEARCH : FIXTURE
    end
    SQA::WallStreetZen.stub(:fetch, fetch, &)
    paths
  end

  def test_props_are_read_from_the_component_script_not_the_context
    data = props

    assert_equal({ signed_in: false, lock_analysts: false }, data[:user])
    assert_equal 'Example Company Inc', data.dig(:company, :name)
  end

  def test_normalize_converts_keys_numbers_dates_and_timestamps
    data = props
    rating = data[:analyst_ratings].last

    assert_in_delta 250.0, rating[:price_target]
    assert_equal 'jane-doe', rating[:analyst_slug]
    assert_equal Time.utc(2026, 12, 10, 7, 14, 22), rating[:timestamp]
    assert_equal Date.new(2026, 12, 17), data.dig(:insight, :date_key)
    assert_equal Date.new(2026, 12, 14), data[:insider_trades].first[:date]
    assert_in_delta 237.25, data[:prices].first[:fair_value]
    assert_equal Time.utc(2026, 9, 30), data[:period_timestamp]
  end

  def test_normalize_keeps_what_it_cannot_read
    data = props

    assert_equal '', data[:next_earnings_announcement_date]
    assert_nil data[:bad_timestamp]
    assert_equal 'Strong Buy', data[:analyst_ratings].first[:consensus]
    assert data.dig(:insight, :has_dividend)
    assert_equal '2026-13-45', SQA::WallStreetZen::Parser.scalar('2026-13-45')
  end

  def test_whole_numbers_become_integers_and_decimals_floats
    parser = SQA::WallStreetZen::Parser

    assert_equal 1993, parser.scalar('1993')
    assert_kind_of Integer, parser.scalar('-42')
    assert_kind_of Float, parser.scalar('250.0')
    assert_in_delta 1.5e-3, parser.scalar('1.5e-3')
  end

  def test_snake_case_keys
    parser = SQA::WallStreetZen::Parser

    assert_equal :price_target_prior, parser.snake('priceTargetPrior')
    assert_equal :ai_component_grade, parser.snake('aiComponentGrade')
    assert_equal :price_change1w, parser.snake('priceChange1w')
  end

  def test_a_page_without_props_raises
    parser = SQA::WallStreetZen::Parser

    assert_match(%r{no props on /x}, assert_raises(ApiError) { parser.props('<html>Not found</html>', '/x') }.message)
    broken = '<script class="js-react-on-rails-component">{not json</script>'
    assert_match(/unreadable props/, assert_raises(ApiError) { parser.props(broken, '/x') }.message)
  end

  def test_company_from_search_takes_the_exact_ticker
    company = SQA::WallStreetZen.company_from_search(SEARCH, 'EXCO')

    assert_equal 42, company.id
    assert_equal '/stocks/us/nasdaq/exco', company.path
    assert_nil SQA::WallStreetZen.company_from_search('{"data":[]}', 'EXCO')
    assert_raises(ApiError) { SQA::WallStreetZen.company_from_search('<html>', 'EXCO') }
  end

  def test_an_unknown_ticker_raises
    SQA::WallStreetZen.stub(:fetch, '{"data":[],"errors":null}') do
      assert_match(/no company with the ticker NOPE/, assert_raises(ApiError) { SQA::WallStreetZen.company('nope') }.message)
    end
  end

  def test_pages_extend_the_company_path_and_are_cached_for_an_hour
    zen = SQA::WallStreetZen
    paths = with_site do
      first = zen.page('exco', :forecast, now: NOW)
      assert_same first, zen.page('EXCO', :forecast, now: NOW + 60)
      zen.page('EXCO', :forecast, now: NOW + SQA::WallStreetZen::CACHE_TTL + 1)
      zen.page('EXCO', :forecast, max_age: 0, now: NOW + SQA::WallStreetZen::CACHE_TTL + 2)
      zen.page('EXCO', now: NOW)
    end

    assert_equal ['/api/companies/search?q=EXCO', *(['/stocks/us/nasdaq/exco/stock-forecast'] * 3), '/stocks/us/nasdaq/exco'],
                 paths
  end

  def test_sections_and_the_zen_rating
    zen = SQA::WallStreetZen
    with_site do
      assert_equal 'John Roe', zen.section('EXCO', :insider_trades, now: NOW).first[:name]
      assert_equal({ zen_rating: :buy, zen_score: 87, value_component_grade: 'B', safety_component_grade: 'D' },
                   zen.zen_rating('EXCO', now: NOW))
    end
  end

  def test_zen_rating_letters_become_recommendations
    catalog = SQA::WallStreetZen::Catalog
    words = %w[A B C D F].map { catalog.zen_rating(zen_rating_grade: it)[:zen_rating] }

    assert_equal %i[strong_buy buy hold sell strong_sell], words
    assert_equal({ zen_rating: 'E', zen_score: 50 }, catalog.zen_rating(zen_rating_grade: 'E', zen_score: 50, price: 1))
    assert_equal({ zen_score: 50 }, catalog.zen_rating(zen_score: 50))
    assert_equal({}, catalog.zen_rating(nil))
  end

  def test_unknown_page_or_section_names_raise
    zen = SQA::WallStreetZen
    with_site do
      assert_raises(SQA::BadParameterError) { zen.page('EXCO', :income_statement, now: NOW) }
      assert_raises(SQA::BadParameterError) { zen.section('EXCO', :short_interest, now: NOW) }
    end
  end

  def test_analyst_pages
    zen = SQA::WallStreetZen
    paths = with_site do
      page = zen.analyst('jane-doe', now: NOW)
      assert_equal '/analysts/jane-doe', page.path
      assert_includes page.keys, :analyst_ratings
      zen.analysts(3, now: NOW)
      assert_raises(ArgumentError) { zen.analysts('three', now: NOW) }
    end

    assert_equal ['/analysts/jane-doe', '/analysts?page=3'], paths
  end

  def test_read_answers_by_status
    zen = SQA::WallStreetZen

    assert_equal 'ok', zen.read(Response.new(200, 'ok'), '/x', NOW)
    assert_match(%r{no page /nope}, assert_raises(ApiError) { zen.read(Response.new(404, ''), '/nope', NOW) }.message)
    assert_raises(ApiError) { zen.read(Response.new(500, ''), '/x', NOW) }
  end

  def test_a_refusal_starts_a_cooldown
    zen = SQA::WallStreetZen

    assert_raises(RateLimitError) { zen.read(Response.new(429, ''), '/x', NOW) }
    assert_raises(RateLimitError) { zen.check_rate_limit!(NOW + 60) }
    assert_nil zen.check_rate_limit!(NOW + SQA::WallStreetZen::RATE_LIMIT_COOLDOWN + 1)
  end

  def test_page_lookups
    page = SQA::WallStreetZen::Page.new(path: '/x', props: props, fetched_at: NOW)

    assert_equal 42, page.dig(:company, :id)
    assert_equal 'B', page[:insight][:zen_rating_grade]
  end

  def test_live_pages
    skip 'set RUN_INTEGRATION_TESTS=1 to read live WallStreetZen pages' unless ENV['RUN_INTEGRATION_TESTS']

    zen = SQA::WallStreetZen
    assert_equal 'NYSE', zen.company('BRK.B').exchange
    assert zen.zen_rating('AAPL', max_age: 0)[:zen_score]
    refute_empty zen.section('AAPL', :analyst_ratings)
  end
end
