# lib/sqa/screener/column.rb
# frozen_string_literal: true

module SQA
  class Screener
    # A value a screen can test, named the way a condition writes it.
    #
    # A name is a price (`close`, `volume`, `adj_close`, ...) or a TA-Lib
    # function, lowercase, with its parts joined by underscores:
    #
    #   <function>[_<option>...][_<output>][_<series>][_prev[N]]
    #
    # - **option** values follow TA-Lib's own order of the function's
    #   options; those left out keep TA-Lib's defaults. Write a decimal
    #   point as `p` (`sar_0p02_0p2`).
    # - **output** picks one output of a function that has several, by its
    #   TA-Lib name with or without the function's prefix or a `_band`
    #   suffix (`macd_hist`, `bbands_upper`, `stoch_slow_d`); the first
    #   output when left out.
    # - **series** is the price a single-series function reads; `close`
    #   when left out (`sma_20_volume`).
    # - **prev** reads the bar before the latest, `prevN` N bars back
    #   (`sma_50_prev`, `close_prev5`). Prices take it too.
    #
    # Examples: `rsi_14`, `sma_200`, `macd_12_26_9_hist`, `bbands_20_2_2_lower`,
    # `max_252` (52-week high), `roc_5`, `atr_14`, `cdlengulfing`.
    Column = Data.define(:name, :call, :output, :series, :offset)

    class Column
      PREV   = /\Aprev(\d*)\z/
      NUMBER = /\A\d+(?:p\d+)?\z/

      class << self
        # @param name [String] a column name as a condition writes it
        # @return [Column]
        # @raise [ArgumentError] when the name is neither a price nor a
        #   TA-Lib function the screener can run
        def parse(name)
          tokens, offset = split_offset(name.split('_'))
          base = tokens.join('_')
          return new(name:, call: nil, output: 0, series: base, offset:) if Bars::SERIES.key?(base)

          tokens, series = split_series(tokens)
          info, rest = find_function(tokens) || raise(ArgumentError, "unknown column: #{name}")
          new(name:, offset:, series: nil, **indicator(info, rest, series))
        end

        # @param tokens [Array<String>]
        # @return [Array(Array<String>, Integer)] the tokens without a
        #   trailing prev token, and how many bars back it reads
        def split_offset(tokens)
          match = PREV.match(tokens.last)
          return [tokens, 0] unless match && tokens.size > 1

          digits = match[1]
          [tokens[...-1], digits.empty? ? 1 : Integer(digits, 10)]
        end

        # @param tokens [Array<String>]
        # @return [Array(Array<String>, String, nil)] the tokens without a
        #   trailing series name, and that name
        def split_series(tokens)
          [2, 1].each do |size|
            next unless tokens.size > size

            series = tokens.last(size).join('_')
            return [tokens[...-size], series] if Bars::SERIES.key?(series)
          end
          [tokens, nil]
        end

        # The TA-Lib function named by the longest leading run of tokens,
        # so `plus_di_14` finds PLUS_DI before PLUS.
        #
        # @param tokens [Array<String>]
        # @return [Array(SQA::TAI::Native::FuncInfo, Array<String>), nil]
        #   the function and the tokens after its name
        def find_function(tokens)
          tokens.size.downto(1).each do |size|
            info = SQA::TAI::Native.function_info(tokens.first(size).join('_').upcase)
            return [info, tokens.drop(size)] if info
          end
          nil
        end

        # @param info [SQA::TAI::Native::FuncInfo]
        # @param rest [Array<String>] option values then output name tokens
        # @param series [String, nil] the series named, if any
        # @return [Hash] the :call and :output of the column
        # @raise [ArgumentError] on an unknown output, or anything {Call.build} refuses
        def indicator(info, rest, series)
          values = rest.take_while { NUMBER.match?(it) }
          {
            call:   Call.build(info, series, values.map { Float(it.tr('p', '.')) }),
            output: output_index(info, rest.drop(values.size).join('_'))
          }
        end

        # @param info [SQA::TAI::Native::FuncInfo]
        # @param selector [String] the output part of a name; empty for the
        #   first output
        # @return [Integer] the output's position among the function's outputs
        # @raise [ArgumentError] when no output answers to the selector
        def output_index(info, selector)
          return 0 if selector.empty?

          prefix = "#{info.name.downcase}_"
          index  = info.outputs.index do |output|
            key = Call.param_key(output.name).to_s
            [key, key.delete_prefix(prefix), key.delete_suffix('_band')].include?(selector)
          end
          index || raise(ArgumentError, "#{info.name.downcase} has no output #{selector}")
        end
      end

      # @param bars [Bars]
      # @return [Numeric, nil] the column's value on the latest bar (or
      #   `offset` bars before it); nil when there are too few bars
      def value(bars)
        values = call ? bars.output(call, output) : bars.series(series)
        return nil unless values && values.size > offset

        found = values[-1 - offset]
        found unless found.is_a?(Float) && found.nan?
      end
    end
  end
end
