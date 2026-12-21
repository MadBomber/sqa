# lib/sqa/wall_street_zen/parser.rb
# frozen_string_literal: true

require 'date'
require 'json'

module SQA
  module WallStreetZen
    # Reads the react_on_rails props out of a WallStreetZen page and
    # normalizes them. The one thing the page layout is relied on for is
    # PROPS_SCRIPT: when the site changes how it embeds its data, fix it there.
    module Parser
      # The script tag holding the page component's props as JSON.
      PROPS_SCRIPT = %r{<script[^>]*class="js-react-on-rails-component"[^>]*>(.*?)</script>}m

      # Strings read as numbers or dates.
      PATTERNS = {
        integer: /\A-?\d+\z/,
        decimal: /\A-?\d+(?:\.\d+)?(?:e-?\d+)?\z/i,
        date: /\A\d{4}-\d{2}-\d{2}\z/
      }.freeze

      # A camelCase key ending in this holds epoch milliseconds.
      MILLISECONDS = /TimestampMs\z|\AtimestampMs\z/

      module_function

      # The page's props, normalized.
      #
      # @param html [String]
      # @param path [String] for the error message
      # @return [Hash{Symbol => Object}]
      # @raise [ApiError] when the page carries no props script, or one that is not JSON
      def props(html, path)
        json = html.to_s[PROPS_SCRIPT, 1]
        ApiError.raise("WallStreetZen: no props on #{path} (not a data page, or a new page layout)") unless json

        normalize(JSON.parse(json))
      rescue JSON::ParserError => e
        ApiError.raise("WallStreetZen: unreadable props on #{path}: #{e.message}")
      end

      # Deeply: Hash keys to snake_case Symbols (a "...TimestampMs" key
      # loses its "_ms" and its value becomes a UTC Time), decimal strings to
      # Floats, whole-number strings to Integers, "YYYY-MM-DD" strings to Dates.
      # Anything else is kept.
      #
      # @param value [Object] parsed JSON
      # @return [Object]
      def normalize(value)
        case value
        when Hash   then value.to_h { |key, item| pair(key, item) }
        when Array  then value.map { |item| normalize(item) }
        when String then scalar(value)
        else value
        end
      end

      # @param key [String] camelCase
      # @param value [Object]
      # @return [Array(Symbol, Object)]
      def pair(key, value)
        return [snake(key.delete_suffix('Ms')), time(value)] if key.match?(MILLISECONDS)

        [snake(key), normalize(value)]
      end

      # @param key [String] "priceTargetPrior"
      # @return [Symbol] :price_target_prior
      def snake(key) = key.gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase.to_sym

      # @param text [String]
      # @return [Integer, Float, Date, String]
      def scalar(text)
        return Integer(text, 10) if text.match?(PATTERNS[:integer])
        return Float(text) if text.match?(PATTERNS[:decimal])
        return Date.iso8601(text) if text.match?(PATTERNS[:date])

        text
      rescue Date::Error
        text
      end

      # @param milliseconds [Integer, String, nil] since the epoch
      # @return [Time, nil] UTC
      def time(milliseconds)
        milliseconds && Time.at(Rational(Integer(milliseconds), 1000)).utc
      rescue ArgumentError, TypeError
        nil
      end
    end
  end
end
