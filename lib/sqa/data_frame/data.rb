# lib/sqa/data_frame/data.rb
# frozen_string_literal: true

require 'json'

class SQA::DataFrame
  # Data class to store stock metadata
  #
  # This class holds metadata about a stock including its ticker symbol,
  # name, exchange, data source, technical indicators, and company overview.
  #
  # @example Creating from named parameters
  #   data = SQA::DataFrame::Data.new(
  #     ticker: 'AAPL',
  #     source: :alpha_vantage,
  #     indicators: { rsi: [30, 70], sma: [20, 50] }
  #   )
  #
  # @example Creating from hash (JSON)
  #   json_data = JSON.parse(File.read('stock_data.json'))
  #   data = SQA::DataFrame::Data.new(json_data)
  #
  class Data
    # @!attribute [rw] ticker
    #   @return [String, nil] Stock ticker symbol (e.g., 'AAPL', 'MSFT')
    # @!attribute [rw] name
    #   @return [String, nil] Company name
    # @!attribute [rw] exchange
    #   @return [String, nil] Exchange where stock trades (e.g., 'NASDAQ', 'NYSE')
    # @!attribute [rw] source
    #   @return [Symbol] Data source (:alpha_vantage, :yahoo_finance)
    # @!attribute [rw] indicators
    #   @return [Hash] Technical indicators configuration and cached values
    # @!attribute [rw] overview
    #   @return [Hash] Company overview data from API
    attr_accessor :ticker, :name, :exchange, :source, :indicators, :overview

    # The attribute names, in to_h order.
    ATTRIBUTES = %i[ticker name exchange source indicators overview].freeze

    # Initializes stock metadata.
    #
    # Can be called in two ways:
    #   1. With a hash: SQA::DataFrame::Data.new(hash) - for JSON deserialization
    #   2. With keyword args: SQA::DataFrame::Data.new(ticker: 'AAPL', source: :alpha_vantage, ...)
    #
    # @param data_hash [Hash, nil] Hash of all attributes (when passed as first positional arg)
    # @param ticker [String, Symbol, nil] Ticker symbol
    # @param name [String, nil] Stock name
    # @param exchange [String, nil] Exchange symbol (e.g., 'NASDAQ', 'NYSE')
    # @param source [Symbol] Data source (:alpha_vantage, :yahoo_finance)
    # @param indicators [Hash] Technical indicators configuration
    # @param overview [Hash] Company overview data
    #
    def initialize(data_hash = nil, ticker: nil, name: nil, exchange: nil, source: :alpha_vantage, indicators: {}, overview: {})
      attributes =
        if data_hash.is_a?(Hash) && ticker.nil?
          # Initialize from hash (JSON deserialization) - called as: new(hash)
          self.class.attributes_from(data_hash, default_source: source)
        else
          # Initialize from named parameters - called as: new(ticker: 'AAPL', ...)
          { ticker:, name:, exchange:, source:, indicators:, overview: }
        end

      @ticker, @name, @exchange, @source, @indicators, @overview = attributes.values_at(*ATTRIBUTES)
    end

    # Reads the attributes from a (JSON) hash with String or Symbol keys.
    # A missing source falls back to default_source and a String source
    # becomes a Symbol; missing indicators/overview become {}.
    #
    # @param hash [Hash]
    # @param default_source [Symbol]
    # @return [Hash{Symbol => Object}] keyed by ATTRIBUTES
    def self.attributes_from(hash, default_source:)
      attributes = ATTRIBUTES.to_h { |key| [key, hash[key.to_s] || hash[key]] }
      source     = attributes[:source] || default_source

      attributes.merge(
        source:     source.is_a?(String) ? source.to_sym : source,
        indicators: attributes[:indicators] || {},
        overview:   attributes[:overview] || {}
      )
    end

    # Serialize to JSON string
    #
    # @return [String] JSON representation
    def to_json(*)
      to_h.to_json(*)
    end

    # Convert to hash
    #
    # @return [Hash] Hash representation
    def to_h
      {
        ticker: @ticker,
        name: @name,
        exchange: @exchange,
        source: @source,
        indicators: @indicators,
        overview: @overview
      }
    end

    # String representation
    #
    # @return [String] Human-readable representation
    def to_s
      "#{@ticker || 'Unknown'} (#{@exchange || 'N/A'}) via #{@source}"
    end
    alias inspect to_s
  end
end
