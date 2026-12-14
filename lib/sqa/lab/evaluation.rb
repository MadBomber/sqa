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

    # The arguments of Lab.evaluate. See there for each field.
    EvaluationRequest = Data.define(:signal, :current, :rows, :cols, :fee, :warmup, :valid, :name, :symbol,
                                    :mcpt_n, :seed) do
      def self.from(options)
        new(fee: nil, warmup: nil, valid: nil, name: 'strategy', symbol: nil, mcpt_n: Mcpt::DEFAULT_PERMUTATIONS,
            seed: 42, **options)
      end

      def axes = [Axis.from(rows, current[0]), Axis.from(cols, current[1])]

      # The fields that name what was evaluated.
      def labels = { name: name, symbol: symbol, current: current }

      # Look-ahead check of the fixed-parameter signal.
      def lookahead(bars, warmup) = Lookahead.check(bars, signal: fixed_signal, warmup: warmup, seed: seed)

      def permutation_test(test) = Lab.permutation_test(test, mcpt_n, seed)

      # The signal with the evaluated parameter pair baked in.
      def fixed_signal = ->(history) { signal.call(history, *current) }

      # Scan settings; a nil warm-up becomes the longest integer window on the grid.
      def scan_setup(axes)
        ScanSetup.new(signal: signal, fee: Costs.resolve(fee), valid: valid,
                      warmup: warmup || Lab.default_warmup(axes, [rows, cols]))
      end
    end

    module_function

    # Backtest, validate and gate one strategy in a single call.
    #
    # @param bars [Bars]
    # @param options [Hash] the request:
    #   signal: [#call] (bars, row_value, col_value) -> positions. Must be causal.
    #   current: [Array(Numeric, Numeric)] the parameter pair being evaluated
    #   rows: [Hash] row axis spec (see Axis.from)
    #   cols: [Hash] column axis spec
    #   fee: [Float, nil] per-side cost; nil = market default
    #   warmup: [Integer, nil] bars to skip; nil = the longest integer window on the grid
    #   valid: [#call, nil] (row, col) -> true when the combination makes sense
    #   name: ('strategy'), symbol: (nil), mcpt_n: (Mcpt::DEFAULT_PERMUTATIONS), seed: (42)
    # @return [Evaluation]
    def evaluate(bars, **options)
      request = EvaluationRequest.from(options)
      axes    = request.axes
      setup   = request.scan_setup(axes)
      test    = setup.backtest(bars, request.fixed_signal.call(bars))
      scan, walk_forward, notes = parameter_validation(bars, axes, setup)

      Evaluation.new(axes: axes, backtest: test, lookahead: request.lookahead(bars, setup.warmup),
                     mcpt: request.permutation_test(test), scan: scan, walk_forward: walk_forward,
                     **request.labels, **diagnostics(test), notes: test.warnings + notes)
    end

    # The parameter scan and the walk-forward over its grid. A step that
    # cannot run is skipped with a note rather than aborting the evaluation.
    # @return [Array(ParamScan::Result, WalkForward::Result, Array<String>)] either result may be nil
    def parameter_validation(bars, axes, setup)
      notes = []
      scan  = attempt(notes, 'parameter scan') { scan_grid(bars, axes, setup) }
      [scan, scan && attempt(notes, 'walk-forward') { walk_scan(bars, scan, setup) }, notes]
    end

    def scan_grid(bars, axes, setup)
      ParamScan.run(bars, *axes.map(&:values), floors: axes.map(&:floor), **setup.to_h)
    end

    def walk_scan(bars, scan, setup) = WalkForward.run(bars, scan.row_vals, scan.col_vals, **setup.to_h)

    # Execution sensitivity and regime split of the fixed-parameter backtest.
    def diagnostics(test)
      { sensitivity: Sensitivity.run(test.bars, test.positions, fee: test.fee),
        regimes: Regimes.analyze(test.returns, test.bars) }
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
