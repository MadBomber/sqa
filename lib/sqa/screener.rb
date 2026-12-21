# lib/sqa/screener.rb
# frozen_string_literal: true

require 'sqlite3'

module SQA
  # A stock screener over the market store: which tickers match these
  # conditions on their latest bar?
  #
  # A condition is an SQLite expression over one row per ticker. Its columns
  # are prices and TA-Lib indicators named as {Column} describes, and the
  # screener works out which to compute from the condition itself, so any of
  # TA-Lib's functions can be screened on by name:
  #
  #   SQA::Screener.run('rsi_14 < 30 AND close > sma_200')
  #   SQA::Screener.run('sma_50_prev < sma_200_prev AND sma_50 > sma_200')   # golden cross
  #   SQA::Screener.run('volume > 2 * sma_20_volume', order: 'roc_1 DESC', limit: 10)
  #   SQA::Screener.run(order: 'roc_1 DESC', limit: 10)                      # top gainers
  #
  # Each row comes back as a Hash of ticker, timestamp, close and every
  # column the condition, the order or `columns:` named. SQL functions work
  # as usual (`abs(close - sma_20) / sma_20 < 0.01`).
  #
  # Prices are read from {SQA::Store::Market} (the newest `bars:` of each
  # ticker) and never written; the condition runs in a private in-memory
  # SQLite database holding only the computed rows.
  #
  # Educational tool: a screen finds tickers whose numbers match, nothing more.
  class Screener
    # Columns every row has that are not computed from prices.
    META = %w[ticker timestamp].freeze

    # What a name in `columns:` must look like.
    NAME = /\A[a-z_][a-z0-9_]*\z/

    # @return [String, nil] the SQL condition
    attr_reader :where

    # @return [String, nil] the SQL ORDER BY expression
    attr_reader :order

    # @return [Integer, nil] the most rows returned
    attr_reader :limit

    # @return [Array<Column>] the computed columns, in the order rows show them
    attr_reader :columns

    # @return [Universe] the tickers and bars screened
    attr_reader :universe

    # @return [Array<String>] the column names asked for with `columns:`,
    #   beyond those the condition and order use
    attr_reader :shown

    # @param where [String, nil] see {#initialize}
    # @return [Array<Hash>] the matching rows
    def self.run(where = nil, **) = new(where, **).run

    # A screener for a screen saved in `screens.yml` (see {Library}).
    #
    #   SQA::Screener.named('golden_cross').run
    #   SQA::Screener.named(:top_gainers, limit: 5, as_of: '2026-12-01').run
    #
    # @param name [String, Symbol] the screen's name in the file
    # @param path [String, Pathname] the screens file; SQA's XDG config
    #   directory by default
    # @param overrides [Hash] keywords of {#initialize} that replace the
    #   saved ones or choose the universe
    # @return [Screener] not yet run
    # @raise [KeyError] when the file has no screen by that name
    # @raise [ArgumentError] when the file is missing or malformed
    def self.named(name, path: Library.default_path, **overrides)
      Library.new(path).fetch(name).screener(**overrides)
    end

    # @param where [String, nil] SQLite condition each ticker's row must meet;
    #   nil keeps every row
    # @param order [String, nil] SQLite ORDER BY expression (`rsi_14`, `roc_1 DESC`)
    # @param limit [Integer, nil] the most rows to return
    # @param columns [Array<String>, String] more columns to show, beyond
    #   those the condition and order use (`"rsi_14 sma_50"`)
    # @param universe [Hash] keywords of {Universe}: store:, tickers:, as_of:,
    #   bars:, stale:
    # @raise [ArgumentError] on a column name the screener does not know
    def initialize(where = nil, order: nil, limit: nil, columns: [], **universe)
      @where    = where
      @order    = order
      @limit    = limit && Integer(limit)
      @shown    = requested(columns)
      @columns  = column_names.map { Column.parse(it) }
      @universe = Universe.new(**universe)
    end

    # @return [Array<Hash>] one Hash per matching ticker, keyed by column name
    # @raise [ArgumentError] when SQLite rejects the condition or order
    def run
      rows = universe.each_bars.map { |ticker, bars| row(ticker, bars) }
      query(universe.current(rows))
    end

    # @return [Array<String>] the column names of each returned row, in order
    def names = META + columns.map(&:name)

    # @return [String] the SELECT run over the computed rows
    def sql
      [
        'SELECT * FROM screen',
        ("WHERE (#{where})" if where),
        ("ORDER BY #{order}" if order),
        ("LIMIT #{limit}" if limit)
      ].compact.join(' ')
    end

    # This screener as a named screen: its condition, order, limit and the
    # columns asked for. The universe (tickers, as_of, ...) is not part of it.
    #
    # @param name [String, Symbol]
    # @param description [String, nil] what the screen looks for
    # @return [Screen]
    def to_screen(name, description: nil)
      Screen.new(name: name.to_s, description:, where:, order:, limit:, columns: (shown.join(' ') unless shown.empty?))
    end

    # Saves this screener as a named screen in a screens file, so that
    # {Screener.named} can run it again. The file keeps its comments and
    # other screens: the screen is added at its end, or with `replace: true`
    # takes the place of the screen already saved under that name. A missing
    # file (and its directory) is created.
    #
    #   SQA::Screener.new('rsi_14 < 30 AND close > sma_200', order: 'rsi_14')
    #                .save(:oversold_uptrend, description: 'Oversold above the 200-day SMA')
    #
    # @param name [String, Symbol] the screen's name: letters, digits, _ and -
    # @param description [String, nil] what the screen looks for
    # @param path [String, Pathname] the screens file; SQA's configured one
    #   by default (see {Library.default_path})
    # @param replace [Boolean] replace a screen already saved under the name
    # @return [Screen] the screen saved
    # @raise [ArgumentError] when the name is taken (and replace is false),
    #   is not a plain name, or the file is not a screens file
    def save(name, description: nil, path: Library.default_path, replace: false)
      screen = to_screen(name, description:)
      ScreensFile.new(path).save(screen, replace:)
      screen
    end

    private

    # The names in columns:, checked.
    def requested(extra)
      wanted = Array(extra).flat_map { it.to_s.downcase.split(/[\s,]+/) }
      bad    = wanted.grep_v(NAME)
      raise ArgumentError, "not a column name: #{bad.join(', ')}" unless bad.empty?

      wanted.uniq
    end

    # close first, then every name in the condition, the order and columns:.
    def column_names = (['close'] + Expression.names(where) + Expression.names(order) + shown).uniq - META

    def row(ticker, bars)
      { 'ticker' => ticker, 'timestamp' => bars.timestamp }.merge(columns.to_h { [it.name, it.value(bars)] })
    end

    def query(rows)
      db = SQLite3::Database.new(':memory:', results_as_hash: true)
      load_rows(db, rows)
      db.execute(sql)
    rescue SQLite3::SQLException => e
      raise ArgumentError, "SQLite rejected the screen (#{e.message}): #{sql}"
    ensure
      db&.close
    end

    def load_rows(db, rows)
      header = names
      db.execute("CREATE TABLE screen (#{header.map { %("#{it}") }.join(', ')})")
      insert = "INSERT INTO screen VALUES (#{Array.new(header.size, '?').join(', ')})"
      db.transaction { rows.each { db.execute(insert, it.values_at(*header)) } }
    end
  end
end

require_relative 'screener/expression'
require_relative 'screener/bars'
require_relative 'screener/call'
require_relative 'screener/column'
require_relative 'screener/universe'
require_relative 'screener/library'
require_relative 'screener/screens_file'
