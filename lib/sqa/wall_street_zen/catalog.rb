# lib/sqa/wall_street_zen/catalog.rb
# frozen_string_literal: true

module SQA
  module WallStreetZen
    # What WallStreetZen pages there are and which named parts they hold.
    module Catalog
      # The pages of one company, by name => path suffix after the company path.
      PAGES = {
        overview: '', forecast: '/stock-forecast', ownership: '/ownership', dividends: '/dividends',
        earnings: '/earnings', revenue: '/revenue', statistics: '/statistics'
      }.freeze

      # Named parts of the company pages: name => [page, key in its props].
      SECTIONS = {
        insight: %i[overview insight], prices: %i[overview prices], news: %i[overview news],
        quarterly_fundamentals: %i[overview quarterly_fundamentals],
        yearly_fundamentals: %i[overview yearly_fundamentals],
        company_fundamentals: %i[overview company_fundamentals],
        industry_companies: %i[overview industry_companies],
        analyst_ratings: %i[forecast analyst_ratings], forecasted_earnings: %i[forecast forecasted_earnings],
        forecasted_revenue: %i[forecast forecasted_revenue], company_estimates: %i[forecast company_estimates],
        insider_trades: %i[ownership insider_trades], top_shareholders: %i[ownership top_shareholders],
        dividends: %i[dividends dividends], quarterly_revenue: %i[revenue quarterly_revenue_history],
        yearly_revenue: %i[revenue yearly_revenue_history], statistics: %i[statistics statistics]
      }.freeze

      # Zen Rating letter => the recommendation WallStreetZen gives it. The
      # letters are percentile bands of about 4,600 stocks: A the top 5%,
      # B the next 15%, C the middle 60%, D the next 15%, F the bottom 5%.
      RECOMMENDATIONS = { 'A' => :strong_buy, 'B' => :buy, 'C' => :hold, 'D' => :sell, 'F' => :strong_sell }.freeze

      # The overview insight fields that make up the Zen Rating.
      ZEN_RATING = %i[
        zen_rating_grade zen_rating_industry_ranking zen_score value_component_grade growth_component_grade
        momentum_component_grade sentiment_component_grade safety_component_grade financials_component_grade
        ai_component_grade valuation_score forecast_score performance_score financials_score dividend_score
      ].freeze

      module_function

      # The Zen Rating fields of an overview insight, with the overall letter
      # (:zen_rating_grade) replaced by its recommendation (:zen_rating).
      # A letter not in RECOMMENDATIONS is kept as given.
      #
      # @param insight [Hash] overview insight, as SQA::WallStreetZen normalizes it
      # @return [Hash{Symbol => Object}] :zen_rating first, then the other ZEN_RATING fields present
      def zen_rating(insight)
        fields = insight.to_h.slice(*ZEN_RATING)
        grade  = fields.delete(:zen_rating_grade)
        { zen_rating: RECOMMENDATIONS.fetch(grade, grade) }.compact.merge(fields)
      end

      # @param name [Symbol] a key of PAGES
      # @return [String] its path suffix
      # @raise [BadParameterError] for any other name
      def page_suffix(name)
        PAGES.fetch(name) { raise BadParameterError, "unknown WallStreetZen page #{name.inspect}; one of #{PAGES.keys.join(', ')}" }
      end

      # @param name [Symbol] a key of SECTIONS
      # @return [Array(Symbol, Symbol)] its page and props key
      # @raise [BadParameterError] for any other name
      def section(name)
        SECTIONS.fetch(name) do
          raise BadParameterError, "unknown WallStreetZen section #{name.inspect}; one of #{SECTIONS.keys.join(', ')}"
        end
      end
    end
  end
end
