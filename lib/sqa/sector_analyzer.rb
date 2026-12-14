# frozen_string_literal: true

require 'kbs/blackboard'

# SQA::SectorAnalyzer - Sector-based analysis with KBS blackboards
#
# Uses separate KBS blackboards for each stock sector to:
# - Track sector-wide patterns
# - Detect sector regime (bull/bear/rotation)
# - Analyze cross-stock correlations
# - Share pattern discoveries across sector
#
# Key Assumption: Stocks in the same sector tend to move together
#
# Example:
#   analyzer = SQA::SectorAnalyzer.new
#   analyzer.add_stock('AAPL', sector: :technology)
#   analyzer.add_stock('MSFT', sector: :technology)
#
#   # Discover patterns for entire tech sector
#   patterns = analyzer.discover_sector_patterns(:technology)
#
# Sectors: :technology, :finance, :healthcare, :energy, :consumer, :industrial

module SQA
  class SectorAnalyzer
    SECTORS = {
      technology: %w[AAPL MSFT GOOGL NVDA AMD INTC],
      finance: %w[JPM BAC GS MS C WFC],
      healthcare: %w[JNJ UNH PFE ABBV TMO MRK],
      energy: %w[XOM CVX COP SLB EOG MPC],
      consumer: %w[AMZN TSLA HD WMT NKE MCD],
      industrial: %w[CAT DE BA MMM HON UPS],
      materials: %w[LIN APD SHW FCX NEM DD],
      utilities: %w[NEE DUK SO D AEP EXC],
      real_estate: %w[AMT PLD CCI EQIX SPG O],
      communications: %w[META NFLX DIS CMCSA T VZ]
    }.freeze

    # A blackboard query: facts of one type whose attributes include every
    # key/value pair of +pattern+.
    FactQuery = Data.define(:type, :pattern) do
      # @param fact [KBS::Fact]
      # @return [Boolean]
      def matches?(fact)
        fact.type == type && fact.attributes.values_at(*pattern.keys) == pattern.values
      end
    end

    # Builders for the rules and fact attribute hashes of sector blackboards.
    module Builders
      module_function

      # Attributes of a :pattern_discovered fact.
      def pattern_discovered(sector, ticker, pattern, pattern_id)
        {
          ticker: ticker,
          pattern_id: pattern_id,
          conditions: pattern.conditions,
          frequency: pattern.frequency,
          avg_gain: pattern.avg_gain,
          sector: sector
        }
      end

      # Attributes of a :sector_pattern fact from a common-pattern summary.
      def sector_pattern(sector, summary)
        stocks = summary[:stocks]
        {
          sector: sector,
          conditions: summary[:conditions],
          stock_count: stocks.size,
          stocks: stocks,
          avg_frequency: summary[:avg_frequency],
          avg_gain: summary[:avg_gain]
        }
      end

      # Rule matching a sector's registered stocks with their discovered
      # patterns (its action is NO_OP_ACTION for now).
      def strength_rule(sector)
        rule = KBS::Rule.new("#{sector}_strength_detection")
        rule.conditions = [
          KBS::Condition.new(:stock_registered, { sector: sector }),
          KBS::Condition.new(:pattern_discovered, { sector: sector })
        ]
        # Could add logic here to assert derived facts
        rule.action = NO_OP_ACTION
        rule
      end
    end

    # Action of the sector strength rule; it only records the match for now.
    NO_OP_ACTION = ->(_facts, _bindings) {}

    attr_reader :blackboards, :stocks_by_sector

    # Where the per-sector KBS blackboard databases live unless a caller says
    # otherwise: a `sectors/` directory beside sqa.db and portfolio.db, so they
    # follow SQA_DATA_DIR like every other SQA database.
    #
    # @return [String]
    def self.default_db_dir = (SQA.data_dir + 'sectors').to_s

    # @param db_dir [String, Pathname] Directory for the `<sector>.db` files
    def initialize(db_dir: self.class.default_db_dir)
      @blackboards = {}
      @stocks_by_sector = Hash.new { |h, k| h[k] = [] }
      @db_dir = db_dir

      # Create directory for blackboard databases
      require 'fileutils'
      FileUtils.mkdir_p(@db_dir)

      # Initialize blackboard for each sector
      SECTORS.each_key do |sector|
        init_sector_blackboard(sector)
      end
    end

    # Add a stock to sector analysis
    #
    # @param stock [SQA::Stock, String] Stock object or ticker
    # @param sector [Symbol] Sector classification
    #
    def add_stock(stock, sector:)
      validate_sector!(sector)

      ticker = stock.is_a?(String) ? stock : stock.ticker
      @stocks_by_sector[sector] << ticker unless @stocks_by_sector[sector].include?(ticker)

      # Assert fact in sector blackboard
      kb = @blackboards[sector]
      kb.add_fact(:stock_registered, {
        ticker: ticker,
        sector: sector,
        registered_at: Time.now.to_i
      })

      ticker
    end

    # Discover patterns for an entire sector
    #
    # @param sector [Symbol] Sector to analyze
    # @param stocks [Array<SQA::Stock>] Stock objects to analyze
    # @param options [Hash] Pattern discovery options
    # @return [Array<Hash>] Sector-wide patterns
    #
    def discover_sector_patterns(sector, stocks, **)
      validate_sector!(sector)

      debug_me "Discovering patterns for #{sector.to_s.upcase} sector - #{stocks.size} stocks"

      all_patterns = stocks.flat_map { |stock| discover_stock_patterns(sector, stock, **) }

      # Detect and assert sector-wide patterns (patterns that appear in multiple stocks)
      sector_patterns = assert_sector_patterns(sector, find_common_patterns(all_patterns))

      debug_me "Sector Analysis Complete - #{all_patterns.size} individual, #{sector_patterns.size} sector-wide patterns"

      sector_patterns
    end

    # Detect sector regime
    #
    # @param sector [Symbol] Sector to analyze
    # @param stocks [Array<SQA::Stock>] Stock objects
    # @return [Hash] Sector regime information
    #
    def detect_sector_regime(sector, stocks)
      validate_sector!(sector)

      # Detect regime for each stock
      regimes = stocks.map { |stock| SQA::MarketRegime.detect(stock) }
      consensus_regime = consensus_regime(regimes)
      sector_strength = sector_strength(regimes, stocks.size)

      assert_sector_regime(sector, consensus_regime, sector_strength)

      {
        sector: sector,
        consensus_regime: consensus_regime,
        sector_strength: sector_strength,
        stock_regimes: regimes,
        detected_at: Time.now
      }
    end

    # Query sector blackboard
    #
    # @param sector [Symbol] Sector to query
    # @param fact_type [Symbol] Type of fact to query
    # @param pattern [Hash] Pattern to match
    # @return [Array<KBS::Fact>] Matching facts
    #
    def query_sector(sector, fact_type, pattern = {})
      query = FactQuery.new(fact_type, pattern)
      @blackboards[sector].working_memory.facts.select { |fact| query.matches?(fact) }
    end

    # Print sector summary
    #
    # @param sector [Symbol] Sector to summarize
    #
    def print_sector_summary(sector)
      kb      = @blackboards[sector]
      divider = "=" * 70

      puts <<~HEADER

        #{divider}
        #{sector.to_s.upcase} SECTOR SUMMARY
        #{divider}
      HEADER

      print_sector_fact_counts(kb)
      print_sector_regime(sector)
      print_sector_patterns(sector)

      puts divider
    end

    private

    # Run pattern discovery for one stock, asserting each pattern in the
    # sector blackboard.
    #
    # @return [Array<Hash>] { ticker:, pattern:, sector: } per pattern
    def discover_stock_patterns(sector, stock, **)
      ticker = stock.ticker
      debug_me "Analyzing #{ticker}..."

      patterns = SQA::StrategyGenerator.new(stock: stock, **).discover_patterns
      patterns.each_with_index.map do |pattern, i|
        @blackboards[sector].add_fact(:pattern_discovered,
                                      Builders.pattern_discovered(sector, ticker, pattern, "#{ticker}_#{i}"))
        { ticker: ticker, pattern: pattern, sector: sector }
      end
    end

    # Assert each common-pattern summary as a :sector_pattern fact.
    # @return [Array<Hash>] summaries
    def assert_sector_patterns(sector, summaries)
      kb = @blackboards[sector]
      summaries.each { |summary| kb.add_fact(:sector_pattern, Builders.sector_pattern(sector, summary)) }
    end

    # Assert the sector regime fact.
    def assert_sector_regime(sector, regime, strength)
      @blackboards[sector].add_fact(:sector_regime, {
        sector: sector,
        regime: regime,
        strength: strength,
        timestamp: Time.now.to_i
      })
    end

    # The most common regime type, or nil when there are no regimes.
    def consensus_regime(regimes)
      regimes.map { |regime| regime[:type] }.tally.max_by { |_type, count| count }&.first
    end

    # Percent of +stock_count+ stocks in a bull regime, rounded to 2 places.
    def sector_strength(regimes, stock_count)
      bull_count = regimes.count { |regime| regime[:type] == :bull }
      (bull_count.to_f / stock_count * 100).round(2)
    end

    # Raises unless the sector is one of the known SECTORS.
    def validate_sector!(sector)
      raise ArgumentError, "Unknown sector: #{sector}" unless SECTORS.key?(sector)
    end

    # Print the count of facts in the blackboard, grouped by type
    def print_sector_fact_counts(kb)
      fact_counts = kb.working_memory.facts.group_by(&:type).transform_values(&:size)

      puts "\nFacts in Blackboard:"
      fact_counts.each do |type, count|
        puts "  #{type}: #{count}"
      end
    end

    # Print the current sector regime, if one has been asserted
    def print_sector_regime(sector)
      regime_facts = query_sector(sector, :sector_regime)
      return unless regime_facts.any?

      latest = regime_facts.last
      puts "\nCurrent Sector Regime:"
      puts "  Type: #{latest[:regime]}"
      puts "  Strength: #{latest[:strength]}%"
    end

    # Print up to the top 3 sector-wide patterns, if any have been discovered
    def print_sector_patterns(sector)
      pattern_facts = query_sector(sector, :sector_pattern)
      return unless pattern_facts.any?

      puts "\nSector-Wide Patterns: #{pattern_facts.size}"
      pattern_facts.first(3).each_with_index { |fact, i| puts pattern_summary(fact, i + 1) }
    end

    # Three-line summary of a :sector_pattern fact, numbered +rank+.
    def pattern_summary(fact, rank)
      [
        "  #{rank}. Conditions: #{fact[:conditions]}",
        "     Stocks: #{fact[:stocks].join(', ')}",
        "     Avg Gain: #{fact[:avg_gain].round(2)}%"
      ].join("\n")
    end

    # Initialize KBS blackboard for a sector
    def init_sector_blackboard(sector)
      db_path = File.join(@db_dir, "#{sector}.db")

      # Create blackboard with persistent storage
      @blackboards[sector] = KBS::Blackboard::Engine.new(db_path: db_path)

      # Define sector-specific rules
      define_sector_rules(sector)
    end

    # Define rules for sector analysis
    def define_sector_rules(sector)
      @blackboards[sector].add_rule(Builders.strength_rule(sector))
    end

    # Find patterns common across multiple stocks
    def find_common_patterns(all_patterns)
      # Group by similar conditions
      grouped = all_patterns.group_by do |entry|
        entry[:pattern].conditions.sort.to_h
      end

      # Find groups with multiple stocks
      common = grouped.select { |_conditions, group| group.size >= 2 }

      common.map { |conditions, group| common_pattern_summary(conditions, group) }
    end

    # Summary of one group of entries sharing +conditions+.
    def common_pattern_summary(conditions, group)
      patterns = group.map { |entry| entry[:pattern] }
      size     = group.size.to_f
      {
        conditions: conditions,
        stocks: group.map { |entry| entry[:ticker] }.uniq,
        avg_frequency: patterns.sum(&:frequency) / size,
        avg_gain: patterns.sum(&:avg_gain) / size
      }
    end
  end
end
