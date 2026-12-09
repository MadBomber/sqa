# lib/sqa/data_frame/series.rb
# frozen_string_literal: true

class SQA::DataFrame
  # One named column of a {Table}: an immutable, ordered list of values.
  #
  # @example
  #   closes = df["close_price"]
  #   closes.to_a   # => [100.0, 101.5, ...]  (oldest first, ready for TA-Lib)
  #   closes.last   # => 101.5
  #
  class Series
    include Enumerable

    # @return [String] Column name
    attr_reader :name

    # @param name [String, Symbol] Column name
    # @param values [Array] Column values, in row order
    def initialize(name, values)
      @name   = name.to_s
      @values = values.to_a.dup.freeze
    end

    # @return [Array] A copy of the values the caller is free to modify
    def to_a = @values.dup

    # @yield [Object] each value, in row order
    # @return [Enumerator, self]
    def each(&)
      return @values.each unless block_given?

      @values.each(&)
      self
    end

    # @return [Integer] Number of values
    def size = @values.size
    alias length size

    # @return [Boolean]
    def empty? = @values.empty?

    # @param index [Integer, Range]
    # @return [Object, Array]
    def [](index) = @values[index]

    # @param count [Integer, nil]
    # @return [Object, Array] Last value, or the last `count` values
    def last(count = nil) = count ? @values.last(count) : @values.last

    # The same values under a different column name.
    #
    # @param new_name [String, Symbol]
    # @return [Series]
    def alias(new_name) = self.class.new(new_name, @values)

    # A same-named series holding the result of the block for every value.
    # Nils stay nil without reaching the block, as in Polars.
    #
    # @yield [Object] each non-nil value
    # @return [Series]
    def map_elements = self.class.new(@name, @values.map { it.nil? ? nil : yield(it) })

    # @return [Float, nil] Arithmetic mean of the non-nil values
    def mean
      count = @values.count { |value| !value.nil? }
      count.zero? ? nil : @values.sum(&:to_f) / count
    end

    # @param other [Object]
    # @return [Boolean] true for a series with the same name and values
    def ==(other) = other.is_a?(self.class) && name == other.name && to_a == other.to_a

    # @return [String]
    def inspect = "#<#{self.class} #{@name.inspect} size=#{size}>"
  end
end
