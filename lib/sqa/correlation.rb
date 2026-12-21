# lib/sqa/correlation.rb
# frozen_string_literal: true

module SQA
  # How closely tickers' daily returns move together, read from the market
  # store: Pearson correlation of close-to-close returns on the dates both
  # tickers traded.
  #
  #   SQA::Correlation.between('nvda', 'amd')                 # => #<data Pair ...correlation=0.81 days=120>
  #   SQA::Correlation.against('nvda').first(5)               # least correlated first: hedge candidates
  #   SQA::Correlation.against('nvda', tickers: %w[amd avgo tsm], days: 250)
  #
  # A low or negative correlation says two prices have tended to move apart
  # over that window, nothing about whether they will. Educational tool.
  module Correlation
    # Trading days of returns compared by default (about six months).
    DEFAULT_DAYS = 120

    # The share of `days` two tickers must have traded together to be compared.
    MIN_SHARE = 0.8

    # One comparison: the other ticker, the correlation (-1..1) and how many
    # shared days of returns it rests on.
    Pair = Data.define(:ticker, :correlation, :days)

    # @param rows [Array<Hash>] price rows oldest first, each with
    #   'timestamp' and 'close_price' (as {SQA::Store::Market#prices} returns)
    # @return [Hash{String => Float}] date => return since the previous row's close
    def self.returns(rows)
      rows.each_cons(2).with_object({}) do |(before, after), out|
        prior = before['close_price'].to_f
        out[after['timestamp']] = (after['close_price'].to_f / prior) - 1 if prior.positive?
      end
    end

    # @param first [Hash{String => Float}] date => return
    # @param second [Hash{String => Float}] date => return
    # @return [Array(Array<Float>, Array<Float>)] both tickers' returns on the
    #   dates both have, in date order
    def self.aligned(first, second)
      dates = (first.keys & second.keys).sort
      [first.values_at(*dates), second.values_at(*dates)]
    end

    # @param xs [Array<Numeric>]
    # @param ys [Array<Numeric>] as many as xs
    # @return [Float, nil] Pearson correlation; nil with fewer than two pairs
    #   or when either side never changes
    def self.pearson(xs, ys)
      return nil if xs.size < 2 || xs.size != ys.size

      scaled_covariance(deviations(xs), deviations(ys))
    end

    # @param dx [Array<Float>] deviations from their mean
    # @param dy [Array<Float>] as many deviations from theirs
    # @return [Float, nil] their covariance over the product of their
    #   spreads; nil when either spread is zero
    def self.scaled_covariance(dx, dy)
      spread = Math.sqrt(dx.sum { it * it } * dy.sum { it * it })
      spread.zero? ? nil : dx.zip(dy).sum { |a, b| a * b } / spread
    end

    # @param values [Array<Numeric>] at least one
    # @return [Array<Float>] each value less the values' mean
    def self.deviations(values)
      mean = values.sum.fdiv(values.size)
      values.map { it - mean }
    end

    # @param ticker [String]
    # @param other [String]
    # @param market [#prices] default SQA::Store.market
    # @param days [Integer] trading days of returns to compare
    # @return [Pair] correlation nil when they share too few days
    def self.between(ticker, other, market: SQA::Store.market, days: DEFAULT_DAYS)
      pair(recent_returns(market, ticker, days), other, recent_returns(market, other, days), min_days(days))
    end

    # Every other ticker's correlation with one ticker, least correlated
    # first. Tickers sharing fewer than {MIN_SHARE} of the days are left out.
    #
    # @param ticker [String]
    # @param market [#prices, #stock_tickers] default SQA::Store.market
    # @param tickers [Array<String>] the tickers to compare; every stock in
    #   the store when omitted
    # @param days [Integer] trading days of returns to compare
    # @return [Array<Pair>]
    def self.against(ticker, market: SQA::Store.market, tickers: market.stock_tickers, days: DEFAULT_DAYS)
      base   = recent_returns(market, ticker, days)
      others = tickers.map { it.to_s.downcase } - [ticker.to_s.downcase]
      others.map { pair(base, it, recent_returns(market, it, days), min_days(days)) }
            .reject { it.correlation.nil? }
            .sort_by(&:correlation)
    end

    # @param base [Hash{String => Float}] the first ticker's returns
    # @param other [String] the second ticker
    # @param returns [Hash{String => Float}] the second ticker's returns
    # @param least [Integer] the fewest shared days worth a correlation
    # @return [Pair]
    def self.pair(base, other, returns, least)
      xs, ys = aligned(base, returns)
      Pair.new(ticker: other.to_s.downcase, correlation: xs.size >= least ? pearson(xs, ys) : nil, days: xs.size)
    end

    # @param days [Integer]
    # @return [Integer] the fewest shared days a comparison over `days` needs
    def self.min_days(days) = [(days * MIN_SHARE).ceil, 2].max

    # @return [Hash{String => Float}] the ticker's newest `days` returns
    def self.recent_returns(market, ticker, days) = returns(market.prices(ticker, limit: Integer(days) + 1))
  end
end
