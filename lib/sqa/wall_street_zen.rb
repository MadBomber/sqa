# lib/sqa/wall_street_zen.rb
# frozen_string_literal: true

#
# WallStreetZen client: https://www.wallstreetzen.com
#
# WallStreetZen has no public API, but its pages are server-rendered by
# react_on_rails: each one carries everything it shows as one JSON object in
# a <script class="js-react-on-rails-component"> tag. Signed out, that JSON
# holds the Zen Rating (strong buy to strong sell) with its A-F component
# grades, the Zen Score (now "Due Diligence Score": the average of five
# 0-100 category scores, each the share of its checks passed), about 250 pass/fail
# "insight" checks, weekly prices with WallStreetZen's fair value, summary
# fundamentals beside industry and market figures, consensus EPS and revenue
# forecasts, analyst ratings with firm, analyst name and price target (the
# newest few arrive `locked: true` with the names left out), insider trades,
# top shareholders, dividend and revenue history, and a ranking of about
# 5,600 analysts by the returns of their past calls.
#
# .company resolves a ticker through the site's search API (one request,
# remembered): the canonical page path carries the exchange
# (/stocks/us/nasdaq/nvda), which a ticker alone does not give. .page reads
# one of Catalog::PAGES for a ticker; .section reads one named part of one (see
# Catalog::SECTIONS); .analyst and .analysts read the analyst pages. Every result is
# normalized by Parser.normalize: snake_case Symbol keys, number strings as
# Integers or Floats, ISO dates as Dates, epoch-millisecond timestamps as UTC Times.
# Values are otherwise as WallStreetZen gives them: most ratios are
# fractions (0.081 for 8.1%), but not all (a market dividend yield of 1.09
# is a percentage), so check a field against the site before relying on it.
#
# It is polite on purpose, like SQA::Finviz: one request per page per
# CACHE_TTL, at most one request every MIN_INTERVAL seconds, and after a
# 429/403 no request at all for RATE_LIMIT_COOLDOWN. robots.txt allows these
# paths. This is an educational tool, not a trading feed.
#
require 'faraday'
require 'json'
require 'uri'
require_relative 'polite'

module SQA
  module WallStreetZen
    extend Polite

    SEARCH_PATH = '/api/companies/search'
    CONNECTION  = Faraday.new(url: 'https://www.wallstreetzen.com')
    HEADERS     = {
      'User-Agent' => 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 ' \
                      '(KHTML, like Gecko) Chrome/131.0 Safari/537.36',
      'Accept' => 'text/html,application/json'
    }.freeze

    CACHE_TTL           = 3_600 # seconds a page is reused (the site refreshes daily)
    MIN_INTERVAL        = 1.0   # seconds between requests
    RATE_LIMIT_COOLDOWN = 900   # seconds without requests after a 429/403

    @cache        = {}
    @companies    = {}
    @mutex        = Mutex.new
    @last_request = nil

    class << self
      # The company a ticker names, from the site's search API; remembered
      # for the life of the process (a company's path does not change).
      #
      # @param ticker [String] "nvda", "BRK.B"
      # @param now [Time] injectable for tests
      # @return [Company]
      # @raise [ApiError] when the search finds no company with that ticker
      def company(ticker, now: Time.now)
        symbol = ticker.to_s.upcase.strip
        @mutex.synchronize { @companies[symbol] ||= find_company(symbol, now) }
      end

      # One page of a company, from memory when fetched recently.
      #
      # @param ticker [String]
      # @param name [Symbol] a key of Catalog::PAGES
      # @param max_age [Numeric] seconds a cached page may be reused (0 always fetches)
      # @param now [Time]
      # @return [Page]
      # @raise [BadParameterError] for a name not in Catalog::PAGES
      def page(ticker, name = :overview, max_age: CACHE_TTL, now: Time.now)
        suffix = Catalog.page_suffix(name)
        cached_page(company(ticker, now: now).path + suffix, max_age: max_age, now: now)
      end

      # One named part of a company's pages (a key of Catalog::SECTIONS).
      #
      # @param ticker [String]
      # @param name [Symbol]
      # @param fresh [Hash] max_age: and now:, as for #page
      # @return [Array<Hash>, Hash, nil]
      # @raise [BadParameterError] for a name not in Catalog::SECTIONS
      def section(ticker, name, **fresh)
        page_name, key = Catalog.section(name)
        page(ticker, page_name, **fresh)[key]
      end

      # The Zen Rating as a recommendation (:strong_buy, :buy, :hold, :sell,
      # :strong_sell), its component grades, and the Zen Score with its
      # category scores, from the overview's insight (see Catalog.zen_rating).
      #
      # @param ticker [String]
      # @param fresh [Hash] max_age: and now:, as for #page
      # @return [Hash{Symbol => Object}]
      def zen_rating(ticker, **fresh)
        Catalog.zen_rating(section(ticker, :insight, **fresh))
      end

      # One analyst's page: :analyst_ranking (rank, percentile, average
      # return, win rate, Sharpe), :ratings ({best:, worst:} calls with entry
      # and exit prices), :color (latest ratings), :companies (coverage).
      #
      # @param slug [String] an :analyst_slug from #section(ticker, :analyst_ratings)
      # @return [Page]
      def analyst(slug, max_age: CACHE_TTL, now: Time.now)
        cached_page("/analysts/#{slug}", max_age: max_age, now: now)
      end

      # One page of the analyst ranking (100 analysts a page, best first):
      # :analysts, and :table with :total_rows.
      #
      # @param number [Integer] page number, from 1
      # @return [Page]
      def analysts(number = 1, max_age: CACHE_TTL, now: Time.now)
        cached_page("/analysts?page=#{Integer(number)}", max_age: max_age, now: now)
      end

      # Forget cached pages and companies, the cooldown and the request clock.
      def reset!
        @mutex.synchronize do
          @cache.clear
          @companies.clear
        end
        self.rate_limited_until = nil
        self.last_request = nil
      end

      # The body of a page or API answer.
      #
      # @param path [String] path and query, from the site root
      # @return [String]
      # @raise [RateLimitError, ApiError]
      def fetch(path, now: Time.now)
        check_rate_limit!(now)
        pace(now)
        read(CONNECTION.get(path, nil, HEADERS), path, now)
      rescue Faraday::Error => e
        ApiError.raise("WallStreetZen: #{e.message}")
      end

      # @param response [#status, #body]
      # @param path [String] for the error message
      # @return [String] the body of a 200 answer
      # @raise [RateLimitError] for 403/429 (starts the cooldown)
      # @raise [ApiError] for any other status
      def read(response, path, now = Time.now) = body!(response, path, "WallStreetZen has no page #{path}", now)

      # The search answer's entry whose ticker is exactly symbol.
      #
      # @param json [String] the search API's answer
      # @param symbol [String] upcased ticker
      # @return [Company, nil]
      def company_from_search(json, symbol)
        found = Array(JSON.parse(json)['data']).find { |entry| entry['ticker'].to_s.upcase == symbol }
        found && Company.new(id: found['id'], ticker: found['ticker'], name: found['name'],
                             exchange: found['exchange'], path: found['url'])
      rescue JSON::ParserError => e
        ApiError.raise("WallStreetZen search answered something other than JSON: #{e.message}")
      end

      private

      def find_company(symbol, now)
        found = company_from_search(fetch("#{SEARCH_PATH}?q=#{URI.encode_www_form_component(symbol)}", now: now), symbol)
        found || ApiError.raise("WallStreetZen has no company with the ticker #{symbol}")
      end

      def cached_page(path, max_age:, now:)
        @mutex.synchronize do
          cached = @cache[path]
          next cached if cached && now - cached.fetched_at < max_age

          @cache[path] = Page.new(path: path, props: Parser.props(fetch(path, now: now), path), fetched_at: now)
        end
      end
    end
  end
end

require_relative 'wall_street_zen/catalog'
require_relative 'wall_street_zen/page'
require_relative 'wall_street_zen/parser'
