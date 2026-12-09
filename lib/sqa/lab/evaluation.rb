# lib/sqa/lab/evaluation.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Everything the Lab learned about one strategy on one instrument.
    Evaluation = Data.define(:name, :symbol, :current, :axes, :backtest, :lookahead, :mcpt, :scan,
                             :walk_forward, :sensitivity, :regimes, :notes) do
      def checks  = Quality.checks(self)
      def verdict = Quality.verdict(checks)

      # @return [String] the full Markdown report
      def to_markdown = Report.markdown(self)

      # @return [Hash] headline numbers, JSON-safe
      def to_h = Report.summary(self)
    end

    # One scan axis: a parameter name and its values.
    Axis = Data.define(:name, :values, :floor) do
      # @param spec [Hash] { name:, values: } or { name:, lo:, hi:, integer:, floor: }
      # @param current [Numeric] the strategy's current value, always kept on the grid
      def self.from(spec, current)
        values = spec[:values] || ParamScan.nice_grid(spec.fetch(:lo), spec.fetch(:hi), current: current,
                                                      integer: spec.fetch(:integer, false))
        floor  = spec.fetch(:floor) { spec[:integer] ? 1 : nil }
        new(name: spec.fetch(:name).to_s, values: floor ? values.select { |v| v >= floor } : values, floor: floor)
      end
    end

    module_function

    # Backtest, validate and gate one strategy in a single call.
    #
    # @param bars [Bars]
    # @param signal [#call] (bars, row_value, col_value) -> positions. Must be causal.
    # @param current [Array(Numeric, Numeric)] the parameter pair being evaluated
    # @param rows [Hash] row axis spec (see Axis.from)
    # @param cols [Hash] column axis spec
    # @param fee [Float, nil] per-side cost; nil = market default
    # @param warmup [Integer, nil] bars to skip; nil = the longest integer window on the grid
    # @param valid [#call, nil] (row, col) -> true when the combination makes sense
    # @return [Evaluation]
    def evaluate(bars, signal:, current:, rows:, cols:, fee: nil, warmup: nil, valid: nil,
                 name: 'strategy', symbol: nil, mcpt_n: Mcpt::DEFAULT_PERMUTATIONS, seed: 42)
      rate   = Costs.resolve(fee)
      axes   = [Axis.from(rows, current[0]), Axis.from(cols, current[1])]
      warmup ||= default_warmup(axes, [rows, cols])
      fixed  = ->(history) { signal.call(history, *current) }
      setup  = { signal: signal, fee: rate, warmup: warmup, valid: valid }
      test   = Backtest.run(bars, fixed.call(bars), fee: rate, warmup: warmup)
      notes  = []
      scan   = attempt(notes, 'parameter scan') { ParamScan.run(bars, *axes.map(&:values), floors: axes.map(&:floor), **setup) }

      Evaluation.new(name: name, symbol: symbol, current: current, axes: axes, backtest: test,
                     lookahead: Lookahead.check(bars, signal: fixed, warmup: warmup, seed: seed),
                     mcpt: permutation_test(test, mcpt_n, seed), scan: scan,
                     walk_forward: scan && attempt(notes, 'walk-forward') { WalkForward.run(bars, scan.row_vals, scan.col_vals, **setup) },
                     sensitivity: Sensitivity.run(test.bars, test.positions, fee: rate),
                     regimes: Regimes.analyze(test.returns, test.bars), notes: test.warnings + notes)
    end

    # The longest bar-count parameter on the grid, so every cell is compared on
    # the same, fully warmed-up stretch of history.
    def default_warmup(axes, specs)
      windows = axes.zip(specs).filter_map { |axis, spec| axis.values.max if spec[:integer] }
      windows.max.to_i
    end

    def permutation_test(test, count, seed)
      Mcpt.run(closes: test.bars.closes, positions: test.positions, fee: test.fee, n: count, seed: seed,
               periods_per_year: test.stats.periods_per_year)
    end

    # Run a validation step; a Lab::Error becomes a note instead of aborting.
    def attempt(notes, label)
      yield
    rescue Error => e
      notes << "#{label} skipped: #{e.message}"
      nil
    end
  end
end
