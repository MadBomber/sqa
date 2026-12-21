# lib/sqa/finviz/quote.rb
# frozen_string_literal: true

module SQA
  module Finviz
    # One ticker's Finviz quote page, parsed.
    #
    # snapshot holds the figures table as Finviz shows it ("1.75B", "15.98%",
    # "17.09 -82.50%", "-" for none), keyed by the snake-cased label
    # (:market_cap, :short_float, :p_e, :eps_ttm, :recom, :target_price, ...;
    # see Parser::KEY_NAMES for the labels renamed). #number reads one as a Float.
    #
    # categories: :sector, :industry, :country, :cap (Mega/Large/.../Micro),
    # :exchange. ratings, insider_trades and news are Arrays of Hashes, newest
    # first. peers and held_by are tickers (held_by: ETFs holding the stock).
    Quote = Data.define(:ticker, :company, :categories, :snapshot, :description, :peers, :held_by,
                        :ratings, :insider_trades, :news, :fetched_at) do
      # @param key [Symbol] a snapshot key
      # @return [Float, nil] the figure as a number (percentages as shown: 15.98)
      def number(key) = Finviz.number(snapshot[key])

      # @return [String, nil]
      def sector = categories[:sector]

      # @return [String, nil]
      def industry = categories[:industry]
    end
  end
end
