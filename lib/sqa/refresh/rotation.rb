# lib/sqa/refresh/rotation.rb
# frozen_string_literal: true

module SQA
  class Refresh
    # Deals tickers out to price sources in turn and forgets a source once
    # it has said it will answer no more requests (a rate limit or a used-up
    # quota). Knows nothing about fetching; it only orders sources.
    #
    # @example
    #   rotation = Rotation.new(%i[yahoo_finance fmp alpha_vantage])
    #   rotation.next_order  # => [:yahoo_finance, :fmp, :alpha_vantage]
    #   rotation.next_order  # => [:fmp, :alpha_vantage, :yahoo_finance]
    #   rotation.drop(:fmp)
    #   rotation.next_order  # => [:yahoo_finance, :alpha_vantage]
    class Rotation
      # @return [Array<Symbol>] the sources still in the rotation, in order
      attr_reader :live

      # @param sources [Array<Symbol>] in the order tickers are dealt to them
      def initialize(sources)
        @live = sources.uniq
        @next = 0 # index in live of the next ticker's own source
      end

      # The live sources for the next ticker: its own source first, then the
      # others in rotation order as fallbacks. Each call moves the rotation
      # on by one.
      #
      # @return [Array<Symbol>] empty once every source is dropped
      def next_order
        return [] if live.empty?

        order = live.rotate(@next)
        @next = (@next + 1) % live.size
        order
      end

      # Takes a source out of the rotation for the rest of the run.
      #
      # @param source [Symbol]
      # @return [void]
      def drop(source)
        index = live.index(source)
        return unless index

        @live = live - [source]
        # Sources after the dropped one shift down a place; keep pointing
        # at the same next source, wrapping past the end.
        @next -= 1 if index < @next
        @next = 0 if @next >= live.size
      end

      # @return [Boolean] true once every source has been dropped
      def empty? = live.empty?
    end
  end
end
