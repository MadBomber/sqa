# lib/sqa/wall_street_zen/page.rb
# frozen_string_literal: true

module SQA
  module WallStreetZen
    # A company as the search API names it; path is its canonical overview
    # page ("/stocks/us/nasdaq/nvda"), which the other pages extend.
    Company = Data.define(:id, :ticker, :name, :exchange, :path)

    # One page's props, normalized (see Parser.normalize). props[:user]
    # says what the site thinks of the reader (signed_in: false); entries it
    # holds back carry locked: true.
    Page = Data.define(:path, :props, :fetched_at) do
      # @param key [Symbol]
      # @return [Object, nil] a top-level prop
      def [](key) = props[key]

      # @param keys [Array<Symbol, Integer>]
      # @return [Object, nil] a nested prop
      def dig(*keys) = props.dig(*keys)

      # @return [Array<Symbol>] the top-level props
      def keys = props.keys
    end
  end
end
