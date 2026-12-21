# lib/sqa/refresh/rotating.rb
# frozen_string_literal: true

module SQA
  class Refresh
    # A refresh that deals tickers one at a time to price sources in turn,
    # instead of batching them through Alpaca: the first ticker goes to the
    # first source, the second to the next, and so on. When a source cannot
    # serve a ticker the next is tried for it; a source that answers with a
    # rate limit or a used-up quota leaves the rotation for the rest of the
    # run.
    #
    #   SQA::Refresh::Rotating.new(sources: %i[fmp yahoo_finance],
    #                              on_drop: ->(source, error) { warn "#{source}: #{error.message}" }).run
    class Rotating < Refresh
      # @return [Array<Symbol>] the sources tickers are dealt to, in order
      attr_reader :sources

      # @param sources [Array<Symbol, String>] keys of {SOURCE_CLASSES}
      # @param on_drop [#call] called with (source, error) when a source
      #   leaves the rotation
      # @param refresh [Hash] keywords of {Refresh#initialize}
      # @raise [ArgumentError] for a source not in {SOURCE_CLASSES}
      def initialize(sources: DEFAULT_SOURCES, on_drop: proc {}, **refresh)
        super(**refresh)
        @sources  = Refresh.known_sources(sources)
        @on_drop  = on_drop
        @rotation = Rotation.new(@sources)
      end

      # @return [String] the sources this run uses, for a report's header
      def via = "#{sources.join(', ')} in rotation"

      # Refreshes every ticker, yielding each outcome as its ticker finishes.
      #
      # @yieldparam outcome [Outcome]
      # @return [Array<Outcome>] in the order of {#tickers}
      def run(&each) = tickers.map { refresh_one(it).tap { |outcome| each&.call(outcome) } }

      # @return [Array<Symbol>] the sources not yet dropped
      def live_sources = @rotation.live

      # @return [String] which sources survived the run, for {#tally}
      def rotation_note
        left = live_sources.empty? ? 'none' : live_sources.join(', ')
        " Sources still in the rotation: #{left}."
      end

      # Refreshes one ticker in rotation: skipped when current, downloaded
      # when new, otherwise updated.
      #
      # @param name [String]
      # @return [Outcome]
      def refresh_one(name)
        before = market.last_price_date(name)
        return Outcome.for(name, :current, before_date: before) if current?(before)

        before ? update(name, before) : first_download(name)
      end

      # Tries the ticker's rotation sources in order until one answers,
      # dropping any that report a rate limit or used-up quota.
      #
      # @param name [String]
      # @param before [String] the newest stored date
      # @return [Outcome]
      def update(name, before)
        errors = []
        @rotation.next_order.each do |source|
          return attempt(name, source, before, errors)
        rescue StandardError => e
          errors << [source, e]
          drop(source, e) if Refresh.source_wide?(e)
        end
        Outcome.for(name, errors.empty? ? :no_sources : :failed, before_date: before, errors:)
      end

      # Downloads a ticker with no stored prices from its rotation source
      # alone, dropping nothing: SQA::Stock.new already falls back across
      # every source, and its combined error says nothing about one source.
      #
      # @param name [String]
      # @return [Outcome]
      def first_download(name)
        source = @rotation.next_order.first
        source ? download(name, source) : Outcome.for(name, :no_sources)
      end

      private

      def drop(source, error)
        @rotation.drop(source)
        @on_drop.call(source, error)
      end
    end
  end
end
