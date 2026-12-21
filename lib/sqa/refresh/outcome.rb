# lib/sqa/refresh/outcome.rb
# frozen_string_literal: true

module SQA
  class Refresh
    # Longest stretch of one source's error message shown in a report line.
    MESSAGE_WIDTH = 70

    # Fields an Outcome leaves out when nothing happened to them.
    OUTCOME_BLANK = { source: nil, before_date: nil, added: 0, errors: [] }.freeze

    # What refreshing one ticker came to.
    #
    # status is one of:
    # - :current     -- already had the last completed session; nothing asked
    # - :updated     -- a source returned bars newer than the stored ones
    # - :downloaded  -- a ticker with no stored prices got its full history
    # - :no_new_bars -- a source answered but had nothing newer; still stale
    # - :failed      -- every source tried for it failed
    # - :no_sources  -- every source had dropped out before its turn
    #
    # errors holds [source, exception] pairs for the sources that failed
    # for this ticker, including ones tried before the one that answered.
    Outcome = Data.define(:ticker, :status, :source, :before_date, :after_date, :added, :errors) do
      # Builds an outcome from only the fields that apply; after_date
      # defaults to before_date (nothing was added).
      #
      # @param ticker [String]
      # @param status [Symbol]
      # @return [Outcome]
      def self.for(ticker, status, **fields)
        fields = OUTCOME_BLANK.merge(fields)
        fields[:after_date] = fields[:before_date] unless fields.key?(:after_date)
        new(ticker:, status:, **fields)
      end

      # @param width [Integer] the widest ticker in the run
      # @return [String] the report line, ticker column padded to width
      def line(width) = "  #{ticker.upcase.ljust(width)}  #{summary}"

      # @return [String] one line for the report
      def summary
        case status
        when :current     then "current (#{after_date})"
        when :updated     then "#{before_date} -> #{after_date} (+#{added} bars) via #{source}"
        when :downloaded  then "downloaded #{added} bars through #{after_date}"
        when :no_new_bars then "STALE since #{before_date}: #{source} had no newer bars"
        when :no_sources  then "#{staleness}: no sources left"
        else "FAILED, #{staleness.downcase} -- #{error_text}"
        end
      end

      # @return [String] how old the stored prices are, or that there are none
      def staleness = before_date ? "STALE since #{before_date}" : 'NO PRICES yet'

      # @return [String] each failed source and its message, one-line and clipped
      def error_text
        errors.map { |(name, error)| "#{name}: #{Refresh.clip(error.message)}" }.join('; ')
      end
    end

    # Squeezes an error message onto one short line.
    #
    # @param message [String]
    # @return [String]
    def self.clip(message)
      text = message.to_s.gsub(/\s+/, ' ').strip
      text.size > MESSAGE_WIDTH ? "#{text[0, MESSAGE_WIDTH - 3]}..." : text
    end

    # Messages that mean a source will refuse every further request this
    # run, not just this ticker. sqa raises RateLimitError only for Yahoo;
    # FMP's and Alpha Vantage's quota answers arrive as a plain ApiError,
    # so they are recognized by wording. FMP's per-symbol 402 ("Premium
    # Query Parameter ... not available under your current subscription")
    # deliberately does not match: other symbols still work there.
    SOURCE_WIDE = Regexp.union(
      /rate limit/i, /too many requests/i, /limit reach/i, /requests per day/i,
      /spreading out/i, /premium endpoint/i, /premium feature/i
    )

    # Whether an error takes its source out of the rotation.
    #
    # @param error [Exception]
    # @return [Boolean]
    def self.source_wide?(error)
      return true if error.is_a?(SQA::ConfigurationError)
      return true if defined?(::RateLimitError) && error.is_a?(::RateLimitError)

      SOURCE_WIDE.match?(error.message.to_s)
    end
  end
end
