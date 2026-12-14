# lib/sqa/lab/lookahead.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Truncation-invariance test for look-ahead bias.
    #
    # A causal signal's value on bar t cannot depend on anything after t, so
    # cutting the tail off the history must leave every earlier signal
    # unchanged. This re-runs the signal on several truncated copies of the
    # bars (always including "drop the last bar") and compares the overlap.
    #
    # Verdicts:
    #   :pass  -- every truncation reproduced the full-history signal
    #   :leak  -- a reproduced difference: the signal reads the future
    #   :skip  -- the signal is not deterministic, so nothing can be concluded.
    #             A skip is NOT a pass and must be reported as "not verified".
    module Lookahead
      CUTS      = 5
      MIN_TAIL  = 20
      TOLERANCE = 1e-9

      Result = Data.define(:verdict, :cuts, :leak_cut, :leak_index, :leak_date) do
        def pass? = verdict == :pass
        def leak? = verdict == :leak
      end

      module_function

      # @param bars [Bars]
      # @param signal [#call] (bars) -> positions
      # @param warmup [Integer] leading bars ignored in the comparison
      # @param cuts [Integer] most truncations to try (always includes dropping the last bar)
      # @param seed [Integer] seeds the random cut lengths
      # @return [Result]
      def check(bars, signal:, warmup: 0, cuts: CUTS, seed: 42)
        full   = Pnl.fill_forward(signal.call(bars))
        points = cut_points(bars.size, warmup, cuts, seed)
        return result(:skip, points) unless same?(full, Pnl.fill_forward(signal.call(bars)), warmup, bars.size)

        points.each do |cut|
          index = first_difference(full, Pnl.fill_forward(signal.call(bars.slice(0...cut))), warmup, cut)
          return result(:leak, points, cut: cut, index: index, date: bars.dates[index]) if index
        end
        result(:pass, points)
      end

      def result(verdict, points, cut: nil, index: nil, date: nil)
        Result.new(verdict: verdict, cuts: points, leak_cut: cut, leak_index: index, leak_date: date)
      end

      # Seeded-random cut lengths in the back two thirds of the history, plus
      # "everything but the last bar".
      def cut_points(size, warmup, count, seed)
        low  = [warmup + MIN_TAIL, size / 3].max
        high = size - 1
        return [high] if low >= high

        rng = Random.new(seed)
        (Array.new(count - 1) { rng.rand(low...high) } << high).uniq.sort
      end

      def same?(left, right, from, upto) = first_difference(left, right, from, upto).nil?

      # Index of the first bar in [from, upto) where the two series disagree.
      def first_difference(left, right, from, upto)
        (from...upto).find { |i| (left[i] - right[i]).abs > TOLERANCE }
      end
    end
  end
end
