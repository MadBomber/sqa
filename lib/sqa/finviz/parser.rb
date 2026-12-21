# lib/sqa/finviz/parser.rb
# frozen_string_literal: true

require 'date'
require 'nokogiri'

module SQA
  module Finviz
    # Reads a Finviz quote page into a Quote. Every selector the page layout
    # depends on is named here, so a Finviz redesign is fixed in one place.
    class Parser
      # The page parts read, by CSS selector (the ratings table has no class
      # of its own: it is found by its RATINGS_HEADER column).
      SELECTORS = {
        snapshot: 'table.snapshot-table2 td', categories: 'a.quote-header_category',
        company: '.quote-header_ticker-wrapper_company', description: '.quote_profile-bio',
        news: 'table.news-table tr[data-news-row]', insiders: 'tr.fv-insider-row'
      }.freeze
      RATINGS_HEADER = 'Rating Change'

      # Multipliers of Finviz's number suffixes.
      SCALE = { 'K' => 1e3, 'M' => 1e6, 'B' => 1e9, 'T' => 1e12 }.freeze

      # Snapshot labels whose snake-cased form would be unhelpful.
      KEY_NAMES = { '52W High' => :high_52w, '52W Low' => :low_52w, 'Change %' => :change_percent }.freeze

      # Finviz prints "EPS next Y" twice: the estimate, then its growth.
      REPEATED_KEYS = { eps_next_y: :eps_next_y_growth }.freeze

      # Screener filter prefix in a category link => category.
      CATEGORIES = { 'sec' => :sector, 'industry' => :industry, 'geo' => :country, 'cap' => :cap,
                     'exch' => :exchange }.freeze

      # Column keys of the ratings and insider tables, and the insider columns that are numbers.
      FIELDS = {
        rating: %i[date action analyst rating_change price_target implied_upside].freeze,
        insider: %i[insider relationship date transaction cost shares value shares_total filed].freeze,
        insider_numbers: %i[cost shares value shares_total].freeze
      }.freeze

      # @param html [String] the quote page
      # @param ticker [String] upcased
      # @param fetched_at [Time] also the date of news marked "Today"
      def initialize(html, ticker, fetched_at: Time.now)
        @doc        = Nokogiri::HTML(html)
        @ticker     = ticker
        @fetched_at = fetched_at
      end

      # @return [Quote]
      # @raise [ApiError] when the page has no snapshot table (not a quote page,
      #   or a layout this parser does not know)
      def quote
        figures = snapshot
        ApiError.raise("Finviz: no snapshot table on the #{@ticker} page (unknown ticker or a new page layout)") if figures.empty?

        Quote.new(ticker: @ticker, company: text(@doc.at_css(SELECTORS[:company])), categories: categories, snapshot: figures,
                  description: text(@doc.at_css(SELECTORS[:description])), peers: screener_tickers('/screener?t=') - [@ticker],
                  held_by: screener_tickers('/screener/etf?t='), ratings: ratings, insider_trades: insider_trades,
                  news: news, fetched_at: @fetched_at)
      end

      # @return [Hash{Symbol => String}] label key => value as shown
      def snapshot
        cells = @doc.css(SELECTORS[:snapshot]).map { Parser.text(it) }
        cells.each_slice(2).with_object({}) do |(label, value), figures|
          figures[Parser.key(label, figures)] = value.to_s
        end
      end

      # @return [Hash{Symbol => String}]
      def categories
        @doc.css(SELECTORS[:categories]).each_with_object({}) do |link, found|
          name = CATEGORIES[link['href'].to_s[/[?&]f=([a-z]+)_/, 1]]
          found[name] = Parser.text(link) if name
        end
      end

      # @param prefix [String] the screener link's path and query start
      # @return [Array<String>] the tickers the first such link lists
      def screener_tickers(prefix)
        href = @doc.css('a[href]').map { it['href'] }.find { it.start_with?(prefix) }
        href.to_s.delete_prefix(prefix).split('&').first.to_s.split(',')
      end

      # @return [Array<Hash>] analyst rating changes, newest first (none without
      #   coverage). Finviz nests its layout tables, so only a table holding
      #   no other table counts.
      def ratings
        table = @doc.css('table').find { |tbl| tbl.css('table').empty? && tbl.css('th').any? { Parser.text(it) == RATINGS_HEADER } }
        return [] unless table

        table.css('tr').filter_map { Parser.rating(it) }
      end

      # @return [Array<Hash>] insider transactions, newest first
      def insider_trades
        @doc.css(SELECTORS[:insiders]).map { Parser.insider_trade(it) }
      end

      # @return [Array<Hash>] headlines, newest first; the date printed on a
      #   day's first row is carried to that day's other rows
      def news
        date = nil
        @doc.css(SELECTORS[:news]).filter_map do |row|
          stamp, date = Parser.news_stamp(text(row.at_css('td')), date, @fetched_at.to_date)
          Parser.news_item(row, stamp)
        end
      end

      private

      def text(node) = Parser.text(node)

      class << self
        # @see Finviz.number
        # @param text [String, nil]
        # @return [Float, nil]
        def number(text)
          match = text.to_s.strip.delete(',$').match(/\A([-+]?\d+(?:\.\d+)?)([KMBT%])?\z/)
          return unless match

          value, suffix = match.captures
          value.to_f * SCALE.fetch(suffix, 1)
        end

        # @param node [Nokogiri::XML::Node, nil]
        # @return [String, nil] its text, whitespace collapsed
        def text(node)
          node && node.text.split.join(' ')
        end

        # @param label [String] a snapshot label
        # @param seen [Hash] keys already used
        # @return [Symbol]
        def key(label, seen)
          key = KEY_NAMES.fetch(label) { label.downcase.gsub(/[^a-z0-9]+/, '_').delete_prefix('_').delete_suffix('_').to_sym }
          seen.key?(key) ? REPEATED_KEYS.fetch(key, :"#{key}_2") : key
        end

        # @param row [Nokogiri::XML::Node] a ratings table row
        # @return [Hash, nil] nil for the header row
        def rating(row)
          cells = row.css('td')
          return if cells.size < FIELDS[:rating].size

          analyst = cells[2].dup.tap { |cell| cell.css('.company-ticker').remove }
          values  = cells.map { text(it) }.tap { it[2] = text(analyst) }
          FIELDS[:rating].zip(values).to_h.merge(date: date(values[0], '%b %d, %Y'))
        end

        # @param row [Nokogiri::XML::Node] an insider table row
        # @return [Hash]
        def insider_trade(row)
          cells = row.css('td')
          trade = FIELDS[:insider].zip(cells.map { text(it) }).to_h
          trade.merge(FIELDS[:insider_numbers].to_h { [it, Finviz.number(trade[it])] })
               .merge(date: date(trade[:date], "%b %d '%y"), filing_url: cells.last&.at_css('a')&.[]('href'))
        end

        # @param cell [String] "Dec-18-26 09:39AM", "Today 12:04PM" or "09:59AM"
        # @param last_date [Date, nil] the date carried from earlier rows
        # @param today [Date]
        # @return [Array(Hash, Date)] {date:, time:} and the date to carry on
        def news_stamp(cell, last_date, today)
          *day, time = cell.to_s.split
          date = case day.first
                 when nil then last_date
                 when 'Today' then today
                 else date(day.first, '%b-%d-%y')
                 end
          [{ date: date&.iso8601, time: time }, date]
        end

        # @param row [Nokogiri::XML::Node] a news row
        # @param stamp [Hash] {date:, time:}
        # @return [Hash, nil] nil for a row without a headline link
        def news_item(row, stamp)
          link = row.at_css('a.tab-link-news') or return
          source = text(row.at_css('.news-link-right span')).to_s.delete_prefix('(').delete_suffix(')')
          { **stamp, headline: text(link), source: source, url: absolute(link['href']) }
        end

        # @param href [String, nil]
        # @return [String, nil] Finviz's own links made absolute
        def absolute(href)
          href&.start_with?('/') ? "#{BASE_URL}#{href}" : href
        end

        # @return [Date, nil] nil for text that is not a date in that format
        def date(text, format)
          Date.strptime(text.to_s, format)
        rescue Date::Error
          nil
        end
      end
    end
  end
end
