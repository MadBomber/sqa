# lib/sqa/screener/bars.rb
# frozen_string_literal: true

module SQA
  class Screener
    # One ticker's recent daily bars as oldest-first price arrays, with each
    # TA-Lib call computed at most once: `macd_hist` and `macd_signal_prev`
    # share one MACD run.
    class Bars
      # Screener series names and the prices columns they read.
      SERIES = {
        'open'      => 'open_price',
        'high'      => 'high_price',
        'low'       => 'low_price',
        'close'     => 'close_price',
        'adj_close' => 'adj_close_price',
        'volume'    => 'volume'
      }.freeze

      # @return [String, nil] date of the newest bar, ISO-8601
      attr_reader :timestamp

      # @param rows [Array<Hash>] price rows oldest first, as
      #   {SQA::Store::Market#prices} returns them
      def initialize(rows)
        @timestamp = rows.last&.fetch('timestamp')
        @series    = SERIES.transform_values { |column| rows.map { it[column] } }
        @results   = {}
      end

      # @return [Boolean] true when there are no bars
      def empty? = @timestamp.nil?

      # @param name [String] a key of {SERIES}
      # @return [Array<Numeric, nil>] that price, oldest first
      def series(name) = @series.fetch(name)

      # Runs a TA-Lib call over these bars, once.
      #
      # @param call [Call]
      # @return [Array<Array>, nil] one Array per output, or nil when a price it
      #   needs is missing on some bar
      def compute(call)
        @results.fetch(call) do
          inputs = call.inputs(self)
          @results[call] = (call.run(inputs) unless inputs.flatten.include?(nil))
        end
      end

      # One output of a TA-Lib call over these bars. TA-Lib returns each
      # output oldest first and ending at the latest bar: the bars it needed
      # to warm up are left off the front.
      #
      # @param call [Call]
      # @param index [Integer] the output's position among the function's outputs
      # @return [Array<Numeric>, nil] that output, or nil as {#compute} says
      def output(call, index) = compute(call)&.at(index)
    end
  end
end
