# lib/sqa/refresh.rb
# frozen_string_literal: true

module SQA
  # Brings daily prices in the market store up to date, printing nothing:
  # each ticker's result comes back as an {Outcome} for the caller to report.
  #
  # SQA::Refresh fetches every stale ticker from Alpaca in batches ({Batch}:
  # one .recent_many call per newest-stored date, up to 100 tickers per
  # request). {Rotating} instead deals tickers one at a time to the sources
  # in turn (alpaca, yahoo_finance, fmp, alpha_vantage by default); a ticker
  # one source cannot serve moves on to the next, and a source that answers
  # with a rate limit or a used-up quota is dropped from the rotation for the
  # rest of the run.
  #
  # Either way, a ticker that already holds the last completed session is
  # skipped without asking anyone, and a ticker with no stored prices is
  # downloaded in full with SQA::Stock.new.
  #
  # In rotation, a ticker with stored prices is updated the way SQA::Stock
  # updates one -- the source's .recent since the newest stored bar, saved to
  # the store, then the price check recorded -- but called directly, because
  # SQA::Stock only warns about a failed update and a refresh needs the error
  # to decide what to do next.
  #
  #   SQA::Refresh.new.run                                   # every stored stock, Alpaca batches
  #   SQA::Refresh.new(tickers: %w[nvda amd]).run { |outcome| report(outcome) }
  #   SQA::Refresh::Rotating.new(sources: %i[fmp yahoo_finance]).run
  class Refresh
    SOURCE_CLASSES = {
      alpaca:        'SQA::DataFrame::Alpaca',
      yahoo_finance: 'SQA::DataFrame::YahooFinance',
      fmp:           'SQA::DataFrame::Fmp',
      alpha_vantage: 'SQA::DataFrame::AlphaVantage'
    }.freeze

    # The sources a rotation deals to when none are named, in order.
    DEFAULT_SOURCES = SOURCE_CLASSES.keys.freeze

    # @return [Array<String>] the tickers this run refreshes, lower-cased, once each
    attr_reader :tickers

    # @param tickers [Array<String>, nil] the tickers to refresh; nil or empty
    #   for every stock in the store
    # @param market [#stock_tickers, #last_price_date, #price_count,
    #   #save_prices, #record_price_check] default SQA::Store.market
    # @param stock_class [Class] built with ticker: and source: for a first
    #   download; default SQA::Stock
    # @param source_classes [Hash{Symbol => Object}] source => anything
    #   answering .recent(ticker, from_date:), and for :alpaca also
    #   .recent_many(tickers, from_date:); a source not named uses its
    #   {SOURCE_CLASSES} adapter
    # @param session [Date, nil] the last completed trading session; default
    #   SQA::MarketCalendar.last_completed_session
    def initialize(tickers: nil, market: nil, stock_class: SQA::Stock, source_classes: {}, session: nil)
      @market         = market
      @stock_class    = stock_class
      @source_classes = source_classes
      @session        = session
      @tickers        = Refresh.ticker_list(tickers, self.market)
    end

    # @param names [Array<String, Symbol>]
    # @return [Array<Symbol>] the names as source keys, in order
    # @raise [ArgumentError] for a source not in {SOURCE_CLASSES}
    def self.known_sources(names)
      keys    = Array(names).map { it.to_s.strip.downcase.to_sym }
      unknown = keys - SOURCE_CLASSES.keys
      raise ArgumentError, "unknown source #{unknown.join(', ')}; expected #{SOURCE_CLASSES.keys.join(', ')}" if unknown.any?

      keys
    end

    # @param names [Array<String>, nil]
    # @param market [#stock_tickers] asked only when no names are given
    # @return [Array<String>] the names lower-cased once each, or every stored stock
    def self.ticker_list(names, market)
      given = Array(names).map { it.to_s.strip.downcase }.reject(&:empty?)
      (given.empty? ? market.stock_tickers : given).uniq
    end

    # The sqa adapter class for a source.
    #
    # @param source [Symbol] a key of {SOURCE_CLASSES}
    # @return [Class]
    def self.adapter(source) = Object.const_get(SOURCE_CLASSES.fetch(source))

    # @return [String] the sources this run uses, for a report's header
    def via = 'alpaca in batches'

    # Refreshes every ticker, yielding each outcome once the batches are done.
    #
    # @yieldparam outcome [Outcome]
    # @return [Array<Outcome>] in the order of {#tickers}
    def run(&each) = batch(tickers).tap { |outcomes| outcomes.each(&each) if each }

    # @param outcomes [Array<Outcome>]
    # @return [String] how many ended each way
    def tally(outcomes)
      counts = outcomes.map(&:status).tally.map { |status, count| "#{status.to_s.tr('_', ' ')} #{count}" }
      "#{counts.join(', ')}.#{rotation_note}"
    end

    # @return [String] nothing; {Rotating} says which sources are left
    def rotation_note = ''

    # The default run: current tickers skipped, stale ones fetched from
    # Alpaca in batches, new ones downloaded from Alpaca one by one.
    #
    # @param names [Array<String>]
    # @return [Array<Outcome>] in the order of names
    def batch(names)
      last_dates = names.to_h { [it, market.last_price_date(it)] }
      groups     = names.group_by { batch_group(last_dates[it]) }
      batch_groups(groups, last_dates).sort_by { names.index(it.ticker) }
    end

    # @param last_date [String, nil] a ticker's newest stored date
    # @return [Symbol] :current, :stale (batched) or :new (downloaded alone)
    def batch_group(last_date)
      return :new unless last_date

      current?(last_date) ? :current : :stale
    end

    # @param groups [Hash{Symbol => Array<String>}] from {#batch_group}
    # @param last_dates [Hash{String => String, nil}]
    # @return [Array<Outcome>] current, then batched, then downloaded
    def batch_groups(groups, last_dates)
      current, stale, fresh = groups.values_at(:current, :stale, :new).map { it || [] }
      current.map { Outcome.for(it, :current, before_date: last_dates[it]) } +
        Batch.new(market:, source: source_class(:alpaca)).update(last_dates.slice(*stale)) +
        fresh.map { download(it, :alpaca) }
    end

    # Downloads a ticker's full history with SQA::Stock.new from a source.
    #
    # @param name [String]
    # @param source [Symbol]
    # @return [Outcome] :downloaded, or :failed with the error
    def download(name, source)
      attempt(name, source, nil, [])
    rescue StandardError => e
      Outcome.for(name, :failed, errors: [[source, e]])
    end

    # Asks one source for a ticker's bars and stores them.
    #
    # @param name [String]
    # @param source [Symbol]
    # @param before [String, nil] the newest stored date, nil for none
    # @param errors [Array] failures on earlier sources for this ticker
    # @return [Outcome]
    # @raise [StandardError] whatever the source raised
    def attempt(name, source, before, errors)
      count = market.price_count(name)
      before ? append(name, source, before) : stock_class.new(ticker: name, source:)
      added = market.price_count(name) - count
      Outcome.for(name, Refresh.status(before, added), source:, before_date: before,
                                                       after_date: market.last_price_date(name), added:, errors:)
    end

    # @param before [String, nil] the newest stored date before asking
    # @param added [Integer] the bars the answer added
    # @return [Symbol] :downloaded, :updated or :no_new_bars
    def self.status(before, added)
      return :downloaded if before.nil?

      added.positive? ? :updated : :no_new_bars
    end

    # Fetches bars after `since` from a source and saves them, recording
    # the check -- SQA::Stock#refresh_prices without its rescue.
    #
    # @return [void]
    def append(name, source, since)
      frame = source_class(source).recent(name, from_date: Date.parse(since))
      market.save_prices(name, frame.to_aofh) if frame
      market.record_price_check(name)
    end

    # @param before [String, nil]
    # @return [Boolean] true when the store already holds the last completed session
    def current?(before) = !before.nil? && Date.parse(before) >= session

    # @return [#stock_tickers, #last_price_date, #price_count, #save_prices, #record_price_check]
    def market = @market ||= SQA::Store.market

    private

    attr_reader :stock_class

    def source_class(source) = @source_classes[source] || Refresh.adapter(source)

    def session = @session ||= SQA::MarketCalendar.last_completed_session
  end
end

require_relative 'refresh/rotation'
require_relative 'refresh/outcome'
require_relative 'refresh/batch'
require_relative 'refresh/rotating'
