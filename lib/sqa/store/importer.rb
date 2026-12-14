# lib/sqa/store/importer.rb
# frozen_string_literal: true

require 'csv'
require 'json'
require 'fileutils'
require_relative 'market'
require_relative 'portfolio'

module SQA
  module Store
    # One-time migration of a legacy `data_dir` into the SQLite stores.
    #
    # The legacy layout was a single flat directory keyed only by ticker, which
    # gave `<ticker>.json` two incompatible meanings: stock metadata written by
    # {SQA::Stock}, and raw `{"summary", "chart"}` caches written by the Yahoo
    # example scripts. This importer tells them apart by *schema* rather than
    # by filename, moves the impostors aside, and leaves every original file
    # where it found it.
    #
    # Nothing is deleted. Price CSVs and metadata JSON are copied into the
    # stores; the source files remain readable until you choose to remove them.
    #
    # @example
    #   report = SQA::Store::Importer.new(data_dir: "~/sqa_data").run
    #   puts report
    #
    class Importer
      # Files whose basename starts with this are the ticker universe, not a
      # per-ticker price file. Mirrors SQA::Ticker::FILENAME_PREFIX.
      TICKER_UNIVERSE_PREFIX = 'dumbstockapi'

      # Where a `{"summary", "chart"}` file gets moved to, relative to data_dir.
      QUARANTINE_DIRNAME = 'quarantined_yahoo_cache'

      # What the run did. Every collection holds ticker symbols or filenames,
      # so a caller can act on the result rather than only print it.
      Report = Data.define(:prices, :metadata, :quarantined, :tickers, :portfolios, :skipped)

      class Report
        # @return [Integer] Total price rows written across all tickers
        def price_rows = prices.values.sum

        def to_s
          <<~REPORT
            Imported into the SQA stores:
              prices        #{prices.size} ticker(s), #{price_rows} row(s)
              metadata      #{metadata.size} stock(s)
              ticker list   #{tickers} symbol(s)
              portfolios    #{portfolios.size} #{portfolios.join(', ')}
              quarantined   #{quarantined.size} file(s)#{quarantine_note}
              skipped       #{skipped.size} file(s)#{skipped_note}
          REPORT
        end

        private

        def quarantine_note = quarantined.empty? ? '' : " -> #{QUARANTINE_DIRNAME}/"

        def skipped_note = skipped.empty? ? '' : ": #{skipped.join(', ')}"
      end

      # @return [Pathname] The legacy data directory being read
      attr_reader :data_dir

      # Report state gathered during one run; `run` starts a fresh one.
      Tally = Struct.new(:prices, :metadata, :quarantined, :tickers, :portfolios, :skipped)

      class Tally
        # @return [Tally] nothing imported yet
        def self.empty = new({}, [], [], 0, [], [])

        # @return [Report] the frozen result of the run
        def to_report = Report.new(**to_h)
      end

      # What a legacy portfolio.csv/trades.csv pair is imported as.
      LEGACY_PORTFOLIO_NAME = 'Imported Portfolio'

      # What read_json answers for a file that is not valid JSON.
      UNPARSEABLE = :unparseable

      # @param data_dir [String, Pathname] Legacy directory to import from
      # @param market [SQA::Store::Market] Destination for stocks/prices/tickers
      # @param portfolio [SQA::Store::Portfolio] Destination for portfolios
      # @param quarantine_dir [String, Pathname, nil] Where impostor JSON goes;
      #   defaults to `<data_dir>/#{QUARANTINE_DIRNAME}`
      def initialize(data_dir:, market: nil, portfolio: nil, quarantine_dir: nil)
        @data_dir       = Pathname.new(data_dir.to_s).expand_path
        @market         = market
        @portfolio      = portfolio
        @quarantine_dir = Pathname.new([quarantine_dir, @data_dir + QUARANTINE_DIRNAME].compact.first.to_s)
        @dry_run        = false
        @tally          = Tally.empty
      end

      # @return [SQA::Store::Market]
      def market = @market ||= Store.market

      # @return [SQA::Store::Portfolio]
      def portfolio = @portfolio ||= Store.portfolio

      # Runs the import.
      #
      # @param dry_run [Boolean] Report what would happen without writing
      # @return [Report]
      def run(dry_run: false)
        @dry_run = dry_run
        @tally   = Tally.empty

        import_metadata
        import_prices
        import_ticker_universe
        import_legacy_portfolio

        @tally.to_report
      end

      # Pure readers for the legacy file formats: no store access, no state.
      module Legacy
        module_function

        # Parses a legacy JSON file.
        #
        # @param file [Pathname]
        # @return [Object] the parsed document, or UNPARSEABLE
        def read_json(file)
          JSON.parse(file.read)
        rescue JSON::ParserError
          UNPARSEABLE
        end

        # The save_stock keywords (besides ticker:) for a legacy metadata document.
        #
        # @param document [Hash] parsed `<ticker>.json`
        # @return [Hash]
        def stock_attributes(document)
          {
            source:     document['source'] || :fmp,
            name:       document['name'],
            exchange:   document['exchange'],
            overview:   document['overview']   || {},
            indicators: document['indicators'] || {}
          }
        end

        # The record_trade keywords (besides portfolio_id:) for one
        # portfolio.csv row, imported as an `open` position.
        #
        # @param row [CSV::Row, Hash]
        # @return [Hash, nil] nil when shares or avg_cost is not positive
        def position(row)
          shares = row['shares'].to_f
          cost   = row['avg_cost'].to_f
          return unless shares.positive? && cost.positive?

          { ticker: row['ticker'], action: 'open', shares:, price: cost, note: 'imported from portfolio.csv' }
        end

        # The record_trade keywords (besides portfolio_id:) for one trades.csv row.
        #
        # @param row [CSV::Row, Hash]
        # @return [Hash, nil] nil when shares or price is not positive
        def trade(row)
          shares = row['shares'].to_f
          price  = row['price'].to_f
          return unless shares.positive? && price.positive?

          { ticker: row['ticker'], action: row['action'].to_s.downcase, shares:, price:,
            commission: row['commission'].to_f, traded_on: row['date'], note: 'imported from trades.csv' }
        end

        # @return [String] the report line for a trades.csv row the store refused
        def skipped_trade_note(file, row, error)
          "#{file.basename} #{row['ticker']} #{row['action']} (#{error.message})"
        end

        # @param hash [Hash] one CSV row
        # @return [Hash, nil] store-shaped row, or nil for a blank/undated row
        def csv_price_row(hash)
          return if blank_row?(hash)

          stamp = hash['timestamp'] || hash['date']
          return if stamp.to_s.strip.empty?

          price_row(hash, stamp)
        end

        def blank_row?(hash) = hash.values.all? { |value| value.to_s.strip.empty? }

        # Store price column => its pre-migration name.
        PRICE_COLUMNS = {
          'open_price'      => 'open',
          'high_price'      => 'high',
          'low_price'       => 'low',
          'close_price'     => 'close',
          'adj_close_price' => 'adjusted_close'
        }.freeze

        # A missing adjusted close falls back to the close.
        def price_row(hash, stamp)
          prices = PRICE_COLUMNS.to_h { |column, legacy| [column, numeric(hash[column] || hash[legacy])] }
          prices['adj_close_price'] ||= prices['close_price']

          { 'timestamp' => stamp, **prices, 'volume' => volume(hash['volume']) }
        end

        def numeric(value) = value.to_s.strip.empty? ? nil : value.to_f

        def volume(value) = value.to_s.strip.empty? ? nil : value.to_i
      end

      class << self
        # Classifies a parsed JSON document without trusting its filename.
        #
        # @param document [Object] Parsed JSON
        # @return [Symbol] :metadata, :yahoo_cache, or :unknown
        def classify(document)
          return :unknown unless document.is_a?(Hash)
          return :metadata    if document.key?('ticker')
          return :yahoo_cache if document.key?('summary') || document.key?('chart')

          :unknown
        end

        # Reads a legacy price CSV into store-shaped rows, tolerating both the
        # current column names and the pre-migration ones (`open`, `high`,
        # `low`, `close`, `date`).
        #
        # @param file [String, Pathname]
        # @return [Array<Hash>] Empty if the file is unreadable or has no rows
        def price_rows_from_csv(file)
          CSV.read(file.to_s, headers: true).filter_map { |row| Legacy.csv_price_row(row.to_h) }
        rescue CSV::MalformedCSVError, Errno::ENOENT
          []
        end
      end

      private

      def import_metadata
        @data_dir.glob('*.json').sort.each { |file| import_json(file) }
      end

      # Routes one JSON file by its schema. A file holding JSON null/false is
      # passed over without being reported, as it always was.
      def import_json(file)
        document = Legacy.read_json(file)
        return unless document

        case self.class.classify(document)
        when :metadata    then save_metadata(file, document)
        when :yahoo_cache then quarantine(file)
        else                   skip(file)
        end
      end

      def save_metadata(file, document)
        ticker = document['ticker'].to_s
        return skip(file) if ticker.empty?

        write { market.save_stock(ticker:, **Legacy.stock_attributes(document)) }
        @tally.metadata << ticker
      end

      # Moved, never deleted -- these files are someone's cache, and the point
      # of the move is only to stop them colliding with a ticker's metadata.
      def quarantine(file)
        write do
          @quarantine_dir.mkpath
          FileUtils.mv(file.to_s, (@quarantine_dir + file.basename).to_s)
        end

        @tally.quarantined << file.basename.to_s
      end

      def import_prices
        @data_dir.glob('*.csv').sort.each do |file|
          import_price_file(file) unless file.basename.to_s.start_with?(TICKER_UNIVERSE_PREFIX)
        end
      end

      def import_price_file(file)
        rows = self.class.price_rows_from_csv(file)
        return skip(file) if rows.empty?

        ticker = file.basename('.csv').to_s.downcase
        write { save_prices(ticker, rows) }
        @tally.prices[ticker] = rows.size
      end

      # A price CSV can exist with no metadata sidecar, and prices are
      # foreign-keyed to stocks, so ensure the parent row exists first.
      def save_prices(ticker, rows)
        market.save_stock(ticker:, source: :fmp) unless market.stock?(ticker)
        market.save_prices(ticker, rows)
      end

      # The newest ticker-universe snapshot wins; older ones are only history.
      def import_ticker_universe
        files = ticker_universe_files
        return if files.empty?

        rows = CSV.read(files.last.to_s, headers: true).map(&:to_h)
        write { market.replace_tickers(rows) }

        @tally.tickers = rows.size
      end

      def ticker_universe_files = @data_dir.children.select { |child| child.basename.to_s.start_with?(TICKER_UNIVERSE_PREFIX) }.sort

      # The legacy portfolio.csv carried positions only -- no cash, no
      # initial_cash, no commission (SQA::Portfolio#save_to_csv never wrote
      # them). Positions therefore arrive as `open` rows, which is exactly
      # what `open` is for: holdings with no recoverable trade history.
      def import_legacy_portfolio
        positions = @data_dir + SQA.config.portfolio_filename
        trades    = @data_dir + SQA.config.trades_filename
        return unless positions.exist? || trades.exist?
        return @tally.skipped << "#{LEGACY_PORTFOLIO_NAME} (name already taken)" if legacy_portfolio_taken?

        @tally.portfolios << LEGACY_PORTFOLIO_NAME
        write { create_legacy_portfolio(positions, trades) }
      end

      # A dry run writes nothing, so it never collides with an existing name.
      def legacy_portfolio_taken? = !@dry_run && !portfolio.portfolio(LEGACY_PORTFOLIO_NAME).nil?

      def create_legacy_portfolio(positions, trades)
        id = portfolio.create_portfolio(name: LEGACY_PORTFOLIO_NAME, kind: 'simulated')
        import_legacy_positions(id, positions) if positions.exist?
        import_legacy_trades(id, trades)       if trades.exist?
      end

      def import_legacy_positions(id, file)
        CSV.foreach(file.to_s, headers: true) do |row|
          trade = Legacy.position(row) or next
          portfolio.record_trade(portfolio_id: id, **trade)
        end
      end

      def import_legacy_trades(id, file)
        CSV.foreach(file.to_s, headers: true) do |row|
          trade = Legacy.trade(row) or next
          portfolio.record_trade(portfolio_id: id, **trade)
        rescue SQA::BadParameterError => e
          # A legacy trades.csv has no guarantee of internal consistency -- it
          # was written without any constraint that a sale be covered.
          @tally.skipped << Legacy.skipped_trade_note(file, row, e)
        end
      end

      def skip(file) = @tally.skipped << file.basename.to_s

      # Store mutations funnel through here so a dry run reports without writing.
      def write
        yield unless @dry_run
      end
    end
  end
end
