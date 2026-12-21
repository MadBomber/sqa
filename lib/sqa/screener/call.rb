# lib/sqa/screener/call.rb
# frozen_string_literal: true

module SQA
  class Screener
    # One TA-Lib function run with given options over a given price series:
    # what every column naming that function, those options and that series
    # shares, whatever output or bar it then reads.
    #
    # Built from TA-Lib's own description of the function (its inputs,
    # optional inputs and outputs), so any TA-Lib function whose inputs are
    # one price series or a set of OHLCV prices can be screened on without
    # code of its own. Functions comparing two series (BETA, CORREL) are not.
    Call = Data.define(:info, :series, :options)

    class Call
      PARAM_TYPE  = SQA::TAI::Native::TA_PARAM_TYPE
      INPUT_FLAGS = SQA::TAI::Native::TA_FLAGS[:TA_InputFlags]

      PRICE_INPUT     = PARAM_TYPE[:TA_Input_Price]
      REAL_INPUT      = PARAM_TYPE[:TA_Input_Real]
      INTEGER_OPTIONS = PARAM_TYPE.values_at(:TA_OptInput_IntegerRange, :TA_OptInput_IntegerList).freeze

      # The OHLCV price flags TA-Lib can ask for, in the order it wants the
      # arrays, each with the screener series that supplies it.
      PRICE_FLAGS = INPUT_FLAGS.values_at(:TA_IN_PRICE_OPEN, :TA_IN_PRICE_HIGH, :TA_IN_PRICE_LOW,
                                          :TA_IN_PRICE_CLOSE, :TA_IN_PRICE_VOLUME)
                               .zip(%w[open high low close volume]).freeze

      # Price flags the screener has no series for.
      UNSUPPORTED_FLAGS = INPUT_FLAGS.values_at(:TA_IN_PRICE_OPENINTEREST, :TA_IN_PRICE_TIMESTAMP).sum

      class << self
        # @param info [SQA::TAI::Native::FuncInfo] the function
        # @param series [String, nil] the price series a single-series input
        #   reads; nil for close
        # @param values [Array<Numeric>] option values in TA-Lib's order;
        #   options left out keep TA-Lib's defaults
        # @return [Call]
        # @raise [ArgumentError] when the function cannot be screened on, is
        #   given more option values than it has options, or is given a
        #   series when it reads OHLCV prices
        def build(info, series, values)
          check_inputs(info)
          check_series(info, series)
          opt_inputs = info.opt_inputs
          raise ArgumentError, "#{info.name} takes at most #{opt_inputs.size} option values" if values.size > opt_inputs.size

          options = opt_inputs.zip(values).take(values.size).to_h do |opt_input, value|
            [param_key(opt_input.name), option_value(opt_input, value)]
          end
          new(info:, series: series || 'close', options:)
        end

        # @param info [SQA::TAI::Native::FuncInfo]
        # @param series [String, nil]
        # @return [void]
        # @raise [ArgumentError] when a series is named for a function with
        #   no single-series input
        def check_series(info, series)
          return if series.nil? || info.inputs.any? { it.type == REAL_INPUT }

          raise ArgumentError, "#{info.name.downcase} reads its own prices; drop _#{series}"
        end

        # @param info [SQA::TAI::Native::FuncInfo]
        # @return [void]
        # @raise [ArgumentError] unless the inputs are at most one price
        #   series plus OHLCV prices
        def check_inputs(info)
          reals, others = info.inputs.partition { it.type == REAL_INPUT }
          return if reals.size <= 1 && others.all? { price_input?(it) }

          raise ArgumentError, "#{info.name} needs inputs the screener cannot supply"
        end

        # @param input [SQA::TAI::Native::InputParam]
        # @return [Boolean] true for an OHLCV price input the bars can fill
        def price_input?(input) = input.type == PRICE_INPUT && !input.flags.anybits?(UNSUPPORTED_FLAGS)

        # An option's keyword or an output's key as sqa-tai names it
        # ("optInFastK_Period" => :fast_k_period, "outRealUpperBand" =>
        # :upper_band). Mirrors SQA::TAI::Native's private
        # normalize_parameter_name. sqa-tai silently ignores an option
        # keyword it does not know, so a test checks that options change the
        # result.
        #
        # @param name [String] TA-Lib's optional-input or output name
        # @return [Symbol]
        def param_key(name)
          name.sub(/\A(optIn|outReal|outInteger|out)/, '')
              .gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2')
              .gsub(/([a-z\d])([A-Z])/, '\1_\2')
              .downcase.to_sym
        end

        # @param opt_input [SQA::TAI::Native::OptInput]
        # @param value [Numeric]
        # @return [Integer, Float] the value in the option's own type
        # @raise [ArgumentError] when a whole-number option is given a fraction
        def option_value(opt_input, value)
          return value.to_f unless INTEGER_OPTIONS.include?(opt_input.type)
          return value.to_i if value == value.to_i

          raise ArgumentError, "#{opt_input.name} takes a whole number, not #{value}"
        end
      end

      # @param bars [Bars]
      # @return [Array<Array>] the arrays to hand TA-Lib, one per input
      def inputs(bars)
        info.inputs.map do |input|
          next bars.series(series) unless input.type == PRICE_INPUT

          price_arrays(bars, input.flags)
        end
      end

      # @param bars [Bars]
      # @param flags [Integer] a price input's TA_InputFlags
      # @return [Array<Array>] the OHLCV arrays those flags ask for, in TA-Lib's order
      def price_arrays(bars, flags) = PRICE_FLAGS.filter_map { |flag, name| bars.series(name) if flags.anybits?(flag) }

      # @param inputs [Array<Array>] from {#inputs}
      # @return [Array<Array>] one Array per output, in TA-Lib's order of
      #   them (sqa-tai returns a bare Array for one output, a Hash for several)
      def run(inputs)
        result = SQA::TAI::Native.public_send(info.name, *inputs, options)
        result.is_a?(Hash) ? result.values : [result]
      end
    end
  end
end
