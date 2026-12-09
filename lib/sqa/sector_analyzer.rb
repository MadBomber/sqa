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

      kb = @blackboards[sector]
      all_patterns = []

      debug_me "Discovering patterns for #{sector.to_s.upcase} sector - #{stocks.size} stocks"

      # Discover patterns for each stock
      stocks.each do |stock|
        ticker = stock.ticker
        debug_me "Analyzing #{ticker}..."

        generator = SQA::StrategyGenerator.new(stock: stock, **)
        patterns = generator.discover_patterns

        # Assert pattern facts in blackboard
        patterns.each_with_index do |pattern, i|
          kb.add_fact(:pattern_discovered, {
            ticker: ticker,
            pattern_id: "#{ticker}_#{i}",
            conditions: pattern.conditions,
            frequency: pattern.frequency,
            avg_gain: pattern.avg_gain,
            sector: sector
          })

          all_patterns << {
            ticker: ticker,
            pattern: pattern,
            sector: sector
          }
        end
      end

      # Detect sector-wide patterns (patterns that appear in multiple stocks)
      sector_patterns = find_common_patterns(all_patterns)

      # Assert sector-wide patterns
      sector_patterns.each do |sp|
        kb.add_fact(:sector_pattern, {
          sector: sector,
          conditions: sp[:conditions],
          stock_count: sp[:stocks].size,
          stocks: sp[:stocks],
          avg_frequency: sp[:avg_frequency],
          avg_gain: sp[:avg_gain]
        })
      end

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

      kb = @blackboards[sector]

      # Detect regime for each stock
      regimes = stocks.map do |stock|
        SQA::MarketRegime.detect(stock)
      end

      # Determine consensus regime
      regime_counts = regimes.group_by { |r| r[:type] }.transform_values(&:size)
      consensus_regime = regime_counts.max_by { |_k, v| v }&.first

      # Calculate sector strength (% of stocks in bull regime)
      bull_count = regimes.count { |r| r[:type] == :bull }
      sector_strength = (bull_count.to_f / stocks.size * 100).round(2)

      result = {
        sector: sector,
        consensus_regime: consensus_regime,
        sector_strength: sector_strength,
        stock_regimes: regimes,
        detected_at: Time.now
      }

      # Assert sector regime fact
      kb.add_fact(:sector_regime, {
        sector: sector,
        regime: consensus_regime,
        strength: sector_strength,
        timestamp: Time.now.to_i
      })

      result
    end

    # Query sector blackboard
    #
    # @param sector [Symbol] Sector to query
    # @param fact_type [Symbol] Type of fact to query
    # @param pattern [Hash] Pattern to match
    # @return [Array<KBS::Fact>] Matching facts
    #
    def query_sector(sector, fact_type, pattern = {})
      kb = @blackboards[sector]
      kb.working_memory.facts.select do |fact|
        next false unless fact.type == fact_type
        pattern.all? { |key, value| fact.attributes[key] == value }
      end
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
      pattern_facts.first(3).each_with_index do |fact, i|
        puts "  #{i + 1}. Conditions: #{fact[:conditions]}"
        puts "     Stocks: #{fact[:stocks].join(', ')}"
        puts "     Avg Gain: #{fact[:avg_gain].round(2)}%"
      end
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
      kb = @blackboards[sector]

      # Rule: Detect sector strength
      rule = KBS::Rule.new("#{sector}_strength_detection") do |r|
        r.conditions = [
          KBS::Condition.new(:stock_registered, { sector: sector }),
          KBS::Condition.new(:pattern_discovered, { sector: sector })
        ]

        r.action = lambda do |facts, bindings|
          # Could add logic here to assert derived facts
        end
      end

      kb.add_rule(rule)
    end

    # Find patterns common across multiple stocks
    def find_common_patterns(all_patterns)
      # Group by similar conditions
      grouped = all_patterns.group_by do |entry|
        entry[:pattern].conditions.sort.to_h
      end

      # Find groups with multiple stocks
      common = grouped.select { |_conditions, group| group.size >= 2 }

      common.map do |conditions, group|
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
end
