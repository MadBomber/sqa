# lib/sqa/polite.rb
# frozen_string_literal: true

module SQA
  # The request manners shared by SQA's page scrapers (SQA::Finviz,
  # SQA::WallStreetZen): at most one request every MIN_INTERVAL seconds, and
  # after the site refuses one (HTTP 403/429) none at all for
  # RATE_LIMIT_COOLDOWN seconds. A scraper module `extend`s this and defines
  # both constants; its last module name is the site name in messages.
  module Polite
    # Statuses a site answers with when it wants fewer requests.
    REFUSED = [403, 429].freeze

    attr_accessor :rate_limited_until, :last_request

    # @raise [RateLimitError] while the cooldown runs
    def check_rate_limit!(now = Time.now)
      wait = rate_limited_until && (rate_limited_until - now)
      RateLimitError.raise("#{site_name} rate limit: not calling it again for #{wait.ceil}s") if wait&.positive?
    end

    # Starts the cooldown when status is a refusal.
    #
    # @param status [Integer]
    # @raise [RateLimitError] for 403/429
    def check_refusal!(status, now = Time.now)
      return unless REFUSED.include?(status)

      cooldown = self::RATE_LIMIT_COOLDOWN
      self.rate_limited_until = now + cooldown
      RateLimitError.raise("#{site_name} refused the request (HTTP #{status}); not calling it again for #{cooldown}s")
    end

    # The body of a 200 answer; any other answer raises.
    #
    # @param response [#status, #body]
    # @param what [String] what was asked for, named in the error message
    # @param not_found [String] the message for a 404
    # @return [String]
    # @raise [RateLimitError] for 403/429 (starts the cooldown)
    # @raise [ApiError] for any other status
    def body!(response, what, not_found, now = Time.now)
      status = response.status
      return response.body.to_s if status == 200

      check_refusal!(status, now)
      ApiError.raise(status == 404 ? not_found : "#{site_name} HTTP #{status} for #{what}")
    end

    # @return [String] "Finviz", "WallStreetZen"
    def site_name = name.split('::').last

    private

    # Waits until MIN_INTERVAL has passed since the last request.
    def pace(now)
      interval = self::MIN_INTERVAL
      waited   = last_request && (now - last_request)
      sleep(interval - waited) if waited && waited < interval
      self.last_request = Time.now
    end
  end
end
