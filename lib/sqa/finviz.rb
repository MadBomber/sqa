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

module SQA
  module Finviz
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
    # HTTP statuses read specially: a refusal starts the cooldown; a redirect is followed once.
    STATUSES            = { refused: [403, 429].freeze, redirect: [301, 302].freeze }.freeze

    @cache        = {}
    @mutex        = Mutex.new
    @last_request = nil

    class << self
      attr_accessor :rate_limited_until, :last_request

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
      def read(response, symbol, now = Time.now)
        status = response.status
        return response.body.to_s if status == 200

        if STATUSES[:refused].include?(status)
          self.rate_limited_until = now + RATE_LIMIT_COOLDOWN
          RateLimitError.raise("Finviz refused the request (HTTP #{status}); not calling it again for #{RATE_LIMIT_COOLDOWN}s")
        end
        ApiError.raise(status == 404 ? "Finviz has no quote page for #{symbol}" : "Finviz HTTP #{status} for #{symbol}")
      end

      # @raise [RateLimitError] while the cooldown runs
      def check_rate_limit!(now = Time.now)
        wait = rate_limited_until && (rate_limited_until - now)
        RateLimitError.raise("Finviz rate limit: not calling it again for #{wait.ceil}s") if wait&.positive?
      end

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
        STATUSES[:redirect].include?(response.status) && location ? CONNECTION.get(location, nil, HEADERS) : response
      end

      private

      # Waits until MIN_INTERVAL has passed since the last request.
      def pace(now)
        waited = last_request && (now - last_request)
        sleep(MIN_INTERVAL - waited) if waited && waited < MIN_INTERVAL
        self.last_request = Time.now
      end
    end
  end
end

require_relative 'finviz/quote'
require_relative 'finviz/parser'
