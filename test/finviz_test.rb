# frozen_string_literal: true

require_relative 'test_helper'

class FinvizTest < Minitest::Test
  FIXTURE = File.read(File.join(__dir__, 'fixtures', 'finviz_quote.html'))
  NOW     = Time.new(2026, 12, 20, 9, 0, 0)

  Response = Struct.new(:status, :body)

  def setup
    SQA::Finviz.reset!
  end

  def parsed
    SQA::Finviz::Parser.new(FIXTURE, 'EXCO', fetched_at: NOW).quote
  end

  def test_header_company_and_categories
    quote = parsed

    assert_equal 'Example Company Inc', quote.company
    assert_equal 'Technology', quote.sector
    assert_equal 'Software - Application', quote.industry
    assert_equal({ sector: 'Technology', industry: 'Software - Application', country: 'USA', cap: 'Small', exchange: 'NASD' },
                 quote.categories)
    assert_equal 'Example Company Inc. makes example software.', quote.description
  end

  def test_snapshot_keys_values_and_the_repeated_label
    snap = parsed.snapshot

    assert_equal '1.75B', snap[:market_cap]
    assert_equal '-', snap[:p_e]
    assert_equal '1.20', snap[:eps_next_y]
    assert_equal '11.40%', snap[:eps_next_y_growth]
    assert_equal '17.09 -82.50%', snap[:high_52w]
    assert_equal '4.18%', snap[:change_percent]
  end

  def test_number_reads_finviz_formats
    finviz = SQA::Finviz

    assert_in_delta 1.75e9, finviz.number('1.75B')
    assert_in_delta 12_686_698.0, finviz.number('12,686,698')
    assert_in_delta 15.98, finviz.number('15.98%')
    assert_in_delta 425.0, finviz.number('$425')
    assert_in_delta(-0.88, finviz.number('-0.88%'))
    assert_nil finviz.number('-')
    assert_nil finviz.number('17.09 -82.50%')
    assert_nil finviz.number(nil)
    assert_in_delta 2.26, parsed.number(:recom)
  end

  def test_peers_leave_out_the_ticker_itself
    quote = parsed

    assert_equal %w[PEER OTHR], quote.peers
    assert_equal %w[VTI IWM], quote.held_by
  end

  def test_ratings_come_from_the_innermost_table_without_logo_letters
    ratings = parsed.ratings

    assert_equal 2, ratings.size
    assert_equal({ date: Date.new(2026, 11, 11), action: 'Upgrade', analyst: 'Acme Research', rating_change: 'Hold → Buy',
                   price_target: '$425', implied_upside: '+25.8%' }, ratings.first)
    assert_equal '$360 → $355', ratings.last[:price_target]
  end

  def test_insider_trades_parse_numbers_dates_and_filing_links
    first, second = parsed.insider_trades

    assert_equal 'Doe Jane', first[:insider]
    assert_equal Date.new(2026, 11, 23), first[:date]
    assert_in_delta 7_791.0, first[:shares]
    assert_in_delta 120_000.0, first[:shares_total]
    assert_equal 'https://www.sec.gov/Archives/edgar/data/1/form4.xml', first[:filing_url]
    assert_nil second[:shares_total]
  end

  def test_news_carries_dates_skips_ads_and_resolves_links
    news = parsed.news

    assert_equal 3, news.size
    assert_equal({ date: '2026-12-18', time: '09:39AM', headline: 'Example beats estimates', source: 'Wire One',
                   url: 'https://example.com/a' }, news[0])
    assert_equal ['2026-12-18', 'https://finviz.com/news/1/example-files'], news[1].values_at(:date, :url)
    assert_equal '2026-12-20', news[2][:date]
  end

  def test_a_page_without_a_snapshot_raises
    error = assert_raises(ApiError) { SQA::Finviz::Parser.new('<html><body>Not found</body></html>', 'NOPE').quote }

    assert_match(/no snapshot table on the NOPE page/, error.message)
  end

  def test_read_answers_by_status
    finviz = SQA::Finviz

    assert_equal 'ok', finviz.read(Response.new(200, 'ok'), 'EXCO', NOW)
    assert_match(/no quote page for NOPE/, assert_raises(ApiError) { finviz.read(Response.new(404, ''), 'NOPE', NOW) }.message)
    assert_raises(ApiError) { finviz.read(Response.new(500, ''), 'EXCO', NOW) }
  end

  def test_a_refusal_starts_a_cooldown
    finviz = SQA::Finviz

    assert_raises(RateLimitError) { finviz.read(Response.new(429, ''), 'EXCO', NOW) }
    assert_raises(RateLimitError) { finviz.check_rate_limit!(NOW + 60) }
    assert_nil finviz.check_rate_limit!(NOW + SQA::Finviz::RATE_LIMIT_COOLDOWN + 1)
  end

  def test_quote_is_cached_for_an_hour
    finviz = SQA::Finviz
    calls  = 0
    fetch  = lambda do |*, **|
      calls += 1
      FIXTURE
    end

    finviz.stub(:fetch_html, fetch) do
      first = finviz.quote('exco', now: NOW)
      assert_same first, finviz.quote('EXCO', now: NOW + 60)
      finviz.quote('EXCO', now: NOW + SQA::Finviz::CACHE_TTL + 1)
      finviz.quote('EXCO', max_age: 0, now: NOW + SQA::Finviz::CACHE_TTL + 2)
    end

    assert_equal 3, calls
  end

  def test_live_quote_page
    skip 'set RUN_INTEGRATION_TESTS=1 to read a live Finviz page' unless ENV['RUN_INTEGRATION_TESTS']

    quote = SQA::Finviz.quote('AAPL', max_age: 0)
    assert_equal 'Apple Inc', quote.company
    assert quote.number(:market_cap)
  end
end
