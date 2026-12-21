# lib/sqa/refresh/batch.rb
# frozen_string_literal: true

module SQA
  class Refresh
    # Updates many stale tickers from one batch-capable source (Alpaca):
    # tickers whose newest stored bar falls on the same date share one
    # .recent_many call, which asks for up to 100 tickers per request.
    #
    # @example
    #   Batch.new(market: SQA::Store.market, source: SQA::DataFrame::Alpaca)
    #        .update('aapl' => '2026-12-11', 'ibm' => '2026-11-25')
    class Batch
      # The source name reported in each Outcome.
      SOURCE = :alpaca

      # @param market [#save_prices, #record_price_check, #price_count, #last_price_date]
      # @param source [#recent_many] answers .recent_many(tickers, from_date:)
      #   with { ticker => frame responding to #to_aofh }
      def initialize(market:, source:)
        @market = market
        @source = source
      end

      # @param last_dates [Hash{String => String}] ticker => newest stored date
      # @return [Array<Outcome>] one per ticker
      def update(last_dates)
        last_dates.group_by { |_, date| date }.flat_map { |date, pairs| update_group(pairs.map(&:first), date) }
      end

      # One .recent_many call for tickers that share a newest stored date.
      # When the call fails, every ticker in it fails with that error.
      #
      # @param tickers [Array<String>]
      # @param since [String] their newest stored date
      # @return [Array<Outcome>]
      def update_group(tickers, since)
        counts = tickers.to_h { [it, @market.price_count(it)] }
        frames = @source.recent_many(tickers, from_date: Date.parse(since))
        tickers.map { store(it, since, frames[it], counts[it]) }
      rescue StandardError => e
        tickers.map { Outcome.for(it, :failed, before_date: since, errors: [[SOURCE, e]]) }
      end

      # Saves one ticker's new bars (if any came back) and records the check;
      # an answer with no bars for a ticker still counts as a check.
      #
      # @param ticker [String]
      # @param since [String]
      # @param frame [#to_aofh, nil]
      # @param count [Integer] the ticker's bar count before saving
      # @return [Outcome]
      def store(ticker, since, frame, count)
        @market.save_prices(ticker, frame.to_aofh) if frame
        @market.record_price_check(ticker)
        added = @market.price_count(ticker) - count
        Outcome.for(ticker, added.positive? ? :updated : :no_new_bars, source: SOURCE, before_date: since,
                                                                      after_date: @market.last_price_date(ticker), added:)
      end
    end
  end
end
