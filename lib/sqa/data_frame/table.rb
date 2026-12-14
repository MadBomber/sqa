# lib/sqa/data_frame/table.rb
# frozen_string_literal: true

require 'csv'

require_relative 'series'

class SQA::DataFrame
  # The columnar table behind {SQA::DataFrame}: named, equal-length columns of
  # plain Ruby values. Pure Ruby, no native extension.
  #
  # A Table is immutable. Every operation that changes the data returns a new
  # Table, so one can be handed around (stock.df.data) without defensive copies.
  #
  # @example
  #   table = SQA::DataFrame::Table.new("timestamp" => %w[2024-01-03 2024-01-02], "close" => [2.0, 1.0])
  #   table.sort("timestamp")["close"].to_a          # => [1.0, 2.0]
  #   table.filter { |row| row["close"] > 1.5 }.height  # => 1
  #
  class Table
    INTEGER = /\A[-+]?\d+\z/
    FLOAT   = /\A[-+]?(\d+\.?\d*|\.\d+)([eE][-+]?\d+)?\z/

    # Converters for an explicit column type given to {.read_csv}.
    TYPE_CASTS = {
      Float   => ->(text) { Float(text) },
      Integer => ->(text) { Integer(Float(text)) },
      String  => ->(text) { text }
    }.freeze

    # Builds a table's columns from CSV text, a Hash of columns or an Array
    # of rows. Extended onto Table, so these are Table's class methods.
    module Construction
      # Parses CSV text (first row is the header) into a Table.
      #
      # Without an explicit type a field becomes an Integer or Float when it
      # looks like one and stays a String otherwise. An empty field is nil.
      #
      # @param source [String, Pathname, IO] A path, or anything that responds to #read
      # @param types [Hash{String => Class}] Column name => Float, Integer or String
      # @return [Table]
      def read_csv(source, types: {})
        table = CSV.parse(csv_text(source), headers: true)

        new(table.headers.compact.to_h { |header| [header, cast_column(table[header], types[header])] })
      end

      # @param source [String, Pathname, IO] A path, or anything that responds to #read
      # @return [String] the CSV text
      def csv_text(source) = source.respond_to?(:read) ? source.read : File.read(source.to_s)

      # @param fields [Array<String, nil>] One column's raw CSV fields
      # @param type [Class, nil] Explicit type, or nil to infer one per field
      # @return [Array]
      def cast_column(fields, type = nil) = fields.map { |field| cast(field, type) }

      # @param field [String, nil] Raw CSV field
      # @param type [Class, nil] Explicit type, or nil to infer one
      # @return [Object]
      def cast(field, type = nil)
        text = field.to_s.strip
        return nil if text.empty?
        return TYPE_CASTS.fetch(type).call(text) if type

        infer(text)
      end

      # @param text [String] A non-empty, stripped field
      # @return [Integer, Float, String]
      def infer(text)
        case text
        when INTEGER then text.to_i
        when FLOAT   then text.to_f
        else text
        end
      end

      # Normalizes any accepted input into a Hash of column name => values.
      #
      # @param source [Table, Hash, Array<Hash>, nil]
      # @return [Hash{String => Array}]
      # @raise [ArgumentError] On an unsupported source or ragged columns
      def columns_from(source)
        columns =
          case source
          when nil   then {}
          when Table then source.to_h
          when Hash  then source.to_h { |name, values| [name.to_s, values.to_a.dup] }
          when Array then columns_from_rows(source)
          else raise ArgumentError, "cannot build a table from #{source.class}"
          end

        validate_lengths(columns)
      end

      # @param rows [Array<Hash>] One hash per row
      # @return [Hash{String => Array}] Columns in first-seen order; a key a row lacks is nil
      def columns_from_rows(rows)
        string_rows = rows.map { |row| row.to_h.transform_keys(&:to_s) }
        names       = string_rows.flat_map(&:keys).uniq
        values      = string_rows.map { |row| row.values_at(*names) }.transpose

        names.zip(values).to_h
      end

      # @param rows [Array<Hash>]
      # @param name [String]
      # @return [Array] Each row's value for `name` (nil where a row lacks it)
      def pluck(rows, name) = rows.map { |row| row[name] }

      # @param columns [Hash{String => Array}]
      # @return [Hash{String => Array}] The same hash
      # @raise [ArgumentError] If the columns differ in length
      def validate_lengths(columns)
        sizes = columns.transform_values(&:size)
        raise ArgumentError, "columns differ in length: #{sizes}" if sizes.values.uniq.size > 1

        columns
      end
    end
    extend Construction

    # @param source [Table, Hash{String, Symbol => Array}, Array<Hash>, nil]
    #   Columns as a hash of arrays, rows as an array of hashes, or nothing
    def initialize(source = nil)
      @columns = self.class.columns_from(source).each_value(&:freeze).freeze
    end

    # @return [Array<String>] Column names, in order
    def columns = @columns.keys

    # @return [Integer] Number of rows
    def height = @columns.empty? ? 0 : @columns.each_value.first.size

    # @return [Integer] Number of columns
    def width = @columns.size

    # @return [Array(Integer, Integer)] [rows, columns]
    def shape = [height, width]

    # @return [Boolean]
    def empty? = height.zero?

    # @param name [String, Symbol]
    # @return [Series]
    # @raise [KeyError] If there is no such column
    def [](name)
      key = name.to_s
      Series.new(key, @columns.fetch(key) { raise KeyError, "no column named #{key.inspect}; have #{columns}" })
    end

    # @return [Hash{String => Array}] Column name => a copy of its values
    def to_h = @columns.transform_values(&:dup)

    # @param named [Boolean] Hashes keyed by column name (true) or bare arrays (false)
    # @return [Array<Hash{String => Object}>, Array<Array>]
    def rows(named: false)
      names = columns
      bare  = @columns.empty? ? [] : @columns.values.transpose
      named ? bare.map { |values| names.zip(values).to_h } : bare
    end

    # Adds columns, or replaces the ones that share a name.
    #
    # @param series [Array<Series>]
    # @return [Table]
    def with_columns(*series)
      self.class.new(series.flatten.each_with_object(to_h) { |column, merged| merged[column.name] = column.to_a })
    end

    # @param mapping [Hash{String, Symbol => String, Symbol}] Old name => new name
    # @return [Table]
    def rename(mapping)
      names = mapping.to_h { |old, new| [old.to_s, new.to_s] }
      self.class.new(@columns.to_h { |name, values| [names.fetch(name, name), values] })
    end

    # Stacks another table's rows beneath this one's.
    #
    # @param other [Table]
    # @return [Table]
    # @raise [ArgumentError] If the column names differ
    def vstack(other)
      unless other.columns.sort == columns.sort
        raise ArgumentError, "cannot stack tables with different columns: #{columns} vs #{other.columns}"
      end

      self.class.new(@columns.to_h { |name, values| [name, values + other[name].to_a] })
    end

    # Keeps the rows for which the block is true.
    #
    # @yield [Hash{String => Object}] each row
    # @return [Table]
    def filter = take(rows(named: true).each_with_index.filter_map { |row, index| index if yield(row) })

    # Drops rows that repeat an earlier (or later) row's values in `subset`.
    #
    # @param subset [Array<String>, String, nil] Columns that define a duplicate (default, or empty: all)
    # @param keep [String, Symbol] "first" or "last" occurrence
    # @return [Table] Rows in their original order
    def unique(subset: nil, keep: 'first')
      names   = Array(subset).map(&:to_s)
      names   = columns if names.empty?
      indexes = (0...height).to_a
      indexes.reverse! if keep.to_s == 'last'

      take(indexes.uniq { |index| values_at_row(index, names) }.sort)
    end

    # Orders the rows by one column. The sort is stable and nils sort last.
    #
    # @param by [String, Symbol] Column to sort on
    # @param descending [Boolean]
    # @return [Table]
    def sort(by, descending: false)
      values = @columns.fetch(by.to_s) { raise KeyError, "no column named #{by.to_s.inspect}" }
      ordered, missing = sorted_indexes(values)
      ordered = ordered.reverse if descending

      take(ordered + missing)
    end

    # @param count [Integer]
    # @return [Table] The first `count` rows
    def head(count = 5) = take((0...height).first(count))

    # @param count [Integer]
    # @return [Table] The last `count` rows
    def tail(count = 5) = take((0...height).last(count))

    # Writes the table as CSV with a header row.
    #
    # @param path [String, Pathname]
    # @return [void]
    def write_csv(path)
      File.write(path.to_s, [columns, *rows].map(&:to_csv).join)
    end

    # @param other [Object]
    # @return [Boolean] true for a table with the same columns, in order, and values
    def ==(other) = other.is_a?(self.class) && columns == other.columns && to_h == other.to_h

    # @return [String]
    def inspect = "#<#{self.class} #{height}x#{width} #{columns}>"

    private

    # @param index [Integer] Row position
    # @param names [Array<String>] Columns to read
    # @return [Array] That row's values in those columns
    def values_at_row(index, names) = names.map { |name| @columns.fetch(name)[index] }

    # @param values [Array] one column's values
    # @return [Array(Array<Integer>, Array<Integer>)] the positions of the
    #   non-nil values in stable ascending order, and the positions of the nils
    def sorted_indexes(values)
      present, missing = (0...values.size).partition { |index| !values[index].nil? }
      [present.sort_by.with_index { |index, position| [values[index], position] }, missing]
    end

    # @param indexes [Array<Integer>] Row positions to keep, in output order
    # @return [Table]
    def take(indexes) = self.class.new(@columns.transform_values { |values| values.values_at(*indexes) })
  end
end
