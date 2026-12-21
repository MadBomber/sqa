# lib/sqa/screener/universe.rb
# frozen_string_literal: true

module SQA
  class Screener
    # Which tickers a screen looks at, and which of their bars.
    #
    # @!attribute store
    #   @return [SQA::Store::Market] where the prices are read; never written
    # @!attribute tickers
    #   @return [Array<String>, nil] lowercase tickers; nil for every ticker
    #     in the store
    # @!attribute as_of
    #   @return [String, nil] the last date read, ISO-8601; nil for the
    #     newest bar held
    # @!attribute bars
    #   @return [Integer] how many of each ticker's newest bars to read:
    #     enough for the slowest indicator to settle (an EMA needs a few times
    #     its period), not the whole history
    # @!attribute stale
    #   @return [Symbol] :skip leaves out tickers whose newest bar is older
    #     than the newest bar of any ticker screened; :keep screens them on
    #     their own newest bar
    Universe = Data.define(:store, :tickers, :as_of, :bars, :stale)

    class Universe
      DEFAULT_BARS = 500
      STALE = %i[skip keep].freeze

      # @raise [ArgumentError] on a stale other than :skip or :keep, or bars
      #   that are not a positive Integer
      def initialize(store: SQA::Store.market, tickers: nil, as_of: nil, bars: DEFAULT_BARS, stale: :skip)
        raise ArgumentError, "stale must be one of #{STALE.inspect}" unless STALE.include?(stale)
        raise ArgumentError, 'bars must be positive' unless Integer(bars).positive?

        super(store:, tickers: tickers&.map { it.to_s.strip.downcase },
              as_of: SQA::Store::Base.iso_date(as_of), bars: Integer(bars), stale:)
      end

      # @return [Array<Array(String, Bars)>] each ticker with prices, and its bars
      def each_bars
        (tickers || store.stock_tickers).filter_map do |ticker|
          found = Bars.new(store.prices(ticker, to: as_of, limit: bars))
          [ticker, found] unless found.empty?
        end
      end

      # @param rows [Array<Hash>] one row per ticker, each with a 'timestamp'
      # @return [Array<Hash>] the rows to screen, as {#stale} says
      def current(rows)
        return rows if stale == :keep

        latest = rows.map { it['timestamp'] }.max
        rows.select { it['timestamp'] == latest }
      end
    end
  end
end
