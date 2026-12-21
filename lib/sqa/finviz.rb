# lib/sqa/finviz.rb
# frozen_string_literal: true

#
# Finviz quote-page client: https://finviz.com/stock?t=TICKER&p=d
#
# Finviz has no free API (its export is part of the paid Elite plan), but its
# public quote page carries what the free JSON sources lack: short interest,
# insider and institutional ownership, the analyst consensus and target
# price, analyst rating changes, insider transactions, peers, earnings date,
# and about 80 snapshot figures. .quote fetches the page once and returns a
# Finviz::Quote parsed by Finviz::Parser.
#
# The page is HTML meant for people, so this is a scraper: when Finviz
# redesigns the page the parser can break (it raises ApiError rather than
# returning nothing silently). It is polite on purpose: one request per
# ticker per CACHE_TTL (Finviz recalculates fundamentals hourly), at most one
# request every MIN_INTERVAL seconds, and after a 429/403 no request at all
# for RATE_LIMIT_COOLDOWN. Quotes are delayed; this is an educational tool.
#
require 'faraday'
require 'nokogiri'
require_relative 'polite'

module SQA
  module Finviz
    extend Polite

    BASE_URL   = 'https://finviz.com'
    QUOTE_PATH = '/stock' # /quote and /quote.ashx answer 301 to it
    CONNECTION = Faraday.new(url: BASE_URL)
    HEADERS    = {
      'User-Agent' => 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 ' \
                      '(KHTML, like Gecko) Chrome/124.0 Safari/537.36',
      'Accept' => 'text/html'
    }.freeze

    CACHE_TTL           = 3_600 # seconds a quote is reused
    MIN_INTERVAL        = 1.0   # seconds between requests
    RATE_LIMIT_COOLDOWN = 900   # seconds without requests after a 429/403
    REDIRECTS           = [301, 302].freeze # followed once

    @cache        = {}
    @mutex        = Mutex.new
    @last_request = nil

    class << self
      # The parsed quote page for a ticker, from memory when fetched recently.
      #
      # @param ticker [String]
      # @param max_age [Numeric] seconds a cached quote may be reused (0 always fetches)
      # @param now [Time] injectable for tests
      # @return [Finviz::Quote]
      # @raise [RateLimitError] during a cooldown or when Finviz refuses
      # @raise [ApiError] for an unknown ticker, another HTTP error, or a page it cannot read
      def quote(ticker, max_age: CACHE_TTL, now: Time.now)
        symbol = ticker.to_s.upcase.strip
        @mutex.synchronize do
          cached = @cache[symbol]
          next cached if cached && now - cached.fetched_at < max_age

          @cache[symbol] = Parser.new(fetch_html(symbol, now: now), symbol, fetched_at: now).quote
        end
      end

      # Forget cached quotes, the cooldown and the request clock.
      def reset!
        @mutex.synchronize { @cache.clear }
        self.rate_limited_until = nil
        self.last_request = nil
      end

      # The quote page's HTML.
      #
      # @param symbol [String] upcased ticker
      # @return [String]
      def fetch_html(symbol, now: Time.now)
        check_rate_limit!(now)
        pace(now)
        read(follow(CONNECTION.get(QUOTE_PATH, { 't' => symbol, 'p' => 'd' }, HEADERS)), symbol, now)
      rescue Faraday::Error => e
        ApiError.raise("Finviz: #{e.message}")
      end

      # @param response [#status, #body]
      # @return [String] the body of a 200 answer
      # @raise [RateLimitError] for 403/429 (starts the cooldown)
      # @raise [ApiError] for any other status
      def read(response, symbol, now = Time.now) = body!(response, symbol, "Finviz has no quote page for #{symbol}", now)

      # A Finviz-formatted number as a Float: "1.75B" => 1.75e9,
      # "12,686,698" => 12686698.0, "15.98%" => 15.98 (percent, as shown),
      # "$425" => 425.0. Nil for "-", blank or anything else.
      #
      # @param text [String, nil]
      # @return [Float, nil]
      def number(text) = Parser.number(text)

      # Follows one redirect, so a moved quote page still answers.
      #
      # @param response [Faraday::Response]
      # @return [Faraday::Response]
      def follow(response)
        location = response.headers['location']
        REDIRECTS.include?(response.status) && location ? CONNECTION.get(location, nil, HEADERS) : response
      end
    end
  end
end

require_relative 'finviz/quote'
require_relative 'finviz/parser'
