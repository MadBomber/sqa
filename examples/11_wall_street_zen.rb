#!/usr/bin/env ruby
# frozen_string_literal: true

# 11_wall_street_zen.rb
#
# SQA::WallStreetZen: everything wallstreetzen.com shows a signed-out reader
# about one stock, read from the JSON each page embeds (no API key, no HTML
# parsing).
#
#   1. Resolve the ticker to its company page through the site's search
#   2. Read the overview, forecast, ownership, dividends, earnings, revenue
#      and statistics pages, and print each part
#   3. Look up the track record of the analysts behind the newest ratings,
#      and the site-wide analyst ranking for comparison
#
# Run it from the repository root (or directly: it is executable):
#   bundle exec ruby examples/11_wall_street_zen.rb TICKER [options]
#
# It makes about 15 requests, a second apart, so a run takes 15-20 seconds.
# Pages are cached for an hour within one run only (the cache is in memory).
#
# NOTE: SQA is an educational tool for learning about markets, NOT production
# trading software. WallStreetZen's fair value and Zen Rating are its own
# models; analyst ratings are opinions. None of this is investment advice.

require_relative 'support/demo_app'

# Prints one ticker's WallStreetZen data, section by section.
class ZenDemo < DemoApp
  SOURCE = 'WallStreetZen'
  USAGE  = <<~USAGE
    Usage: 11_wall_street_zen.rb TICKER [options]

    Shows everything SQA::WallStreetZen can find out about one stock:
    company, Zen Rating, fair value and valuation, prices, fundamentals,
    the site's pass/fail checks, analyst consensus, every analyst rating,
    analysts' track records, EPS and revenue forecasts, ownership, insider
    trades, dividends, earnings, revenue history, company statistics,
    news, industry peers and the site-wide analyst ranking.

    Options:
      -n, --rows N       rows to show in long tables (default 10; 0 = all)
      -a, --analysts N   analyst track records to look up (default 5)
          --raw          print every page's full data as JSON instead
      -h, --help         show this help

    Examples:
      bundle exec ruby examples/11_wall_street_zen.rb NVDA
      bundle exec ruby examples/11_wall_street_zen.rb brk.b --rows 0
      bundle exec ruby examples/11_wall_street_zen.rb AAPL --raw > aapl.json

    Requires network access to www.wallstreetzen.com; no API key.
    An educational tool: none of this is investment advice.
  USAGE

  PAGES = SQA::WallStreetZen::Catalog::PAGES.keys
  
  def self.defaults = { analysts: 5, raw: false }
  
  def self.add_options(opts, options)
    opts.on('-a', '--analysts N', Integer) { options[:analysts] = it }
    opts.on('--raw') { options[:raw] = true }
  end
  
  private
  
  def zen = SQA::WallStreetZen
  
  # --- the whole report ------------------------------------------------------
  
  def report
    @company = zen.company(@ticker)
    return dump if @options[:raw]
  
    header
    %i[zen_rating valuation prices fundamentals checks analyst_consensus analyst_ratings track_records
       forecasts ownership insider_trades dividends earnings revenue statistics news peers analyst_ranking]
      .each { section(it) }
    puts "\nNot investment advice: WallStreetZen's models and analysts' opinions, shown for learning."
  end
  
  def page(name) = zen.page(@ticker, name)

  def overview = page(:overview)

  def insight = overview[:insight].to_h

  def header
    company = overview[:company].to_h
    puts <<~HEADER
      #{company[:name]} (#{@company.ticker}, #{@company.exchange}) -- WallStreetZen
      https://www.wallstreetzen.com#{@company.path}
      Industry: #{company[:industry_name]}   company id #{@company.id}   data as of #{insight[:date_key]}

    HEADER
    puts wrap(company[:description].to_s)
  end

  # --- overview ----------------------------------------------------------------

  def zen_rating
    heading('Zen Rating')
    info     = insight
    industry = overview[:industry_insight].to_h
    puts "  Overall #{info[:zen_rating_grade]} (Zen Score #{info[:zen_score]}), ranked " \
         "##{info[:zen_rating_industry_ranking]} of #{industry[:zen_rating_company_count]} in its industry"
    grades = %w[value growth momentum sentiment safety financials ai]
    puts "  Components: #{grades.map { "#{it} #{info[:"#{it}_component_grade"]}" }.join(', ')}"
    scores = %w[valuation forecast performance financials dividend]
    table(%w[Score Stock Industry], scores.map { [it, info[:"#{it}_score"], industry[:"#{it}_score"]] })
  end

  def valuation
    heading('Valuation')
    info  = insight
    price = info[:price].to_f
    fair  = info[:fair_value]
    puts "  Price #{money(price)}, WallStreetZen fair value #{money(fair)}" \
         "#{" (#{pct((fair / price) - 1)} upside)" if fair && price.positive?}"
    puts "  52-week range #{money(info[:price52_week_low])} - #{money(info[:price52_week_high])}"
    ratios = { 'P/E' => %i[price_earnings_ratio industry_price_earnings_ratio market_price_earnings_ratio],
               'P/B' => %i[price_to_book_value industry_price_to_book_value market_price_to_book_value],
               'P/S' => %i[price_sales_ratio industry_price_sales_ratio market_price_sales_ratio] }
    rows = ratios.map { |label, keys| [label, *keys.map { number(info[it]) }] }
    rows << ['Forward P/E', number(info[:forward_price_earnings_ratio]), '', '']
    rows << ['PEG', number(info[:price_earnings_to_growth]), '', '']
    table(%w[Ratio Stock Industry Market], rows)
  end

  def prices
    points = Array(overview[:prices])
    heading("Daily prices and fair value (#{points.size} trading days)")
    recent = overview[:recent_price].to_h
    puts "  Change to #{recent[:date]}: " +
         %w[1w 1m 3m 1y].map { "#{it} #{pct(recent[:"price_change#{it}"])}" }.join(', ')
    rows = newest(points).map { [day(it[:timestamp]), money(it[:price]), money(it[:fair_value]), big(it[:volume])] }
    table(%w[Date Price FairValue Volume], limit(rows))
  end

  def fundamentals
    heading('Fundamentals (quarterly, then yearly)')
    %i[quarterly_fundamentals yearly_fundamentals].each do |key|
      rows = newest(overview[key]).map do |row|
        [row[:date_key], big(row[:revenue]), big(row[:net_income]), pct(row[:net_margin]),
         number(row[:debt_to_equity_ratio]), big(row[:assets]), big(row[:liabilities]),
         big(row[:net_cash_flow_from_operations])]
      end
      table(%w[Period Revenue NetIncome Margin D/E Assets Liabilities OpCashFlow], rows)
    end
  end

  # The site's yes/no checks behind the Zen Score.
  def checks
    heading('Pass/fail checks')
    flags = insight.select { |_, value| [true, false].include?(value) }
    passed, failed = flags.partition { |_, value| value }.map { |list| list.map { it.first.to_s.tr('_', ' ') } }
    puts wrap("Passed (#{passed.size}): #{passed.join(', ')}")
    puts wrap("Failed (#{failed.size}): #{failed.join(', ')}")
  end

  # --- forecast page -----------------------------------------------------------

  def forecast = page(:forecast)

  def analyst_consensus
    heading('Analyst consensus')
    info = forecast[:insight].to_h
    puts "  #{info[:consensus]} from #{info[:rating_count]} ratings: #{info[:rating_strong_buys]} strong buy, " \
         "#{info[:rating_buys]} buy, #{info[:rating_holds]} hold, #{info[:rating_sells]} sell, " \
         "#{info[:rating_strong_sells]} strong sell"
    puts "  Price target #{money(info[:target_price])} (#{money(info[:target_price_low])} - " \
         "#{money(info[:target_price_high])}, #{info[:target_price_count]} targets), " \
         "#{pct(info[:target_price_mean_percentage_difference])} from the price"
    top = insight
    puts "  Top-rated analysts' target #{money(top[:top_target_price])} (#{top[:top_target_price_count]} targets)"
  end

  def analyst_ratings
    ratings = Array(forecast[:analyst_ratings])
    heading("Analyst ratings (#{ratings.size}; #{ratings.count { it[:locked] }} locked for signed-out readers)")
    rows = ratings.map do |r|
      [day(r[:timestamp]), r[:firm_name] || '(locked)', r[:analyst_name], r[:action_rating], r[:rating_text] || r[:consensus],
       money(r[:price_target]), money(r[:price_target_prior]), r[:analyst_percentile]]
    end
    table(%w[Date Firm Analyst Action Rating Target Prior Pctile], limit(rows))
  end

  def track_records
    named = Array(forecast[:analyst_ratings]).reject { it[:locked] }.uniq { it[:analyst_slug] }.first(@options[:analysts])
    heading("Track records of #{named.size} analysts behind the newest named ratings")
    rows = named.map { track_record_row(it) }
    table(%w[Analyst Firm Rank Pctile Ratings WinRate AvgReturn Sharpe], rows)
    puts "  Ranked among #{@total_ranked} analysts by the returns of their past ratings." if @total_ranked
  end

  def track_record_row(rating)
    page = zen.analyst(rating[:analyst_slug])
    rank = page[:analyst_ranking].to_h
    @total_ranked ||= page[:total_ranked_analysts]
    [rating[:analyst_name], rating[:firm_name], rank[:ranking], rank[:percentile], rank[:rating_count],
     pct(rank[:win_rate]), pct(rank[:avg_return]), number(rank[:sharpe])]
  rescue ApiError => e
    [rating[:analyst_name], rating[:firm_name], "(#{e.message})"]
  end

  def forecasts
    heading('Consensus forecasts')
    page = forecast
    { earnings_per_share: [page[:forecasted_earnings], 1], sales: [page[:forecasted_revenue], 1e6] }
      .each do |prefix, (rows, scale)|
        table(["FY (#{prefix == :sales ? 'revenue' : 'EPS'})", 'Ends', 'Mean', 'Low', 'High', 'Analysts'],
              Array(rows).map { forecast_row(it, prefix, scale) })
      end
    info = page[:insight].to_h
    growth = %w[earnings revenue].map do |kind|
      [kind, *['', 'industry_', 'market_'].map { pct(info[:"#{it}forecast_#{kind}_growth_rate"]) }]
    end
    table(%w[Growth/yr Stock Industry Market], growth)
  end

  def forecast_row(row, prefix, scale)
    values = %i[mean low high].map { row[:"#{prefix}_#{it}"] && (row[:"#{prefix}_#{it}"] * scale) }
    [row[:period_fiscal_year], row[:period_end_date], *values.map { scale == 1 ? money(it) : big(it) },
     row[:"#{prefix}_count"]]
  end

  # --- ownership page ----------------------------------------------------------

  def ownership
    heading('Ownership')
    page = page(:ownership)
    info = page[:insight].to_h
    puts "  Insiders #{pct(info[:insider_shares_percentage])}, institutions #{pct(info[:institutional_shares_percentage])}, " \
         "public #{pct(info[:general_shares_percentage])}; net insider shares #{big(info[:net_insider_shares])}"
    rows = Array(page[:top_shareholders]).map do |s|
      [s[:rank], s[:display_name], s[:shareholder_type], big(s[:shares]), big(s[:value]), pct(s[:percentage_of_total])]
    end
    table(%w[Rank Holder Type Shares Value Share], limit(rows))
  end

  def insider_trades
    trades = Array(page(:ownership)[:insider_trades])
    heading("Insider trades (#{trades.size} in the last year)")
    rows = trades.map { [it[:date], it[:name], it[:title], big(it[:shares]), money(it[:price])] }
    table(%w[Date Insider Title Shares Price], limit(rows))
  end

  # --- dividends, earnings, revenue, statistics --------------------------------

  def dividends
    heading('Dividends')
    page = page(:dividends)
    info = page[:insight].to_h
    return puts('  Pays no dividend.') unless info[:has_dividend]

    latest = page[:latest_dividend].to_h
    puts "  #{money(info[:dividend_per_share])} a year (#{pct(info[:dividend_yield])} yield, industry " \
         "#{pct(info[:industry_dividend_yield])}), paid #{info[:dividend_frequency].to_i} times a year, " \
         "payout ratio #{pct(info[:payout_ratio])}"
    puts "  Latest: #{money(latest[:value])} ex #{latest[:ex_dividend_date]}, paid #{latest[:payment_date]}; " \
         "stable #{info[:dividend_stability]}, growing #{info[:dividend_growth]}"
    rows = newest(page[:dividends]).map { [day(it[:timestamp]), money(it[:dividend_per_share]), pct(it[:dividend_yield])] }
    table(%w[Date PerShare Yield], limit(rows))
  end

  def earnings
    heading('Earnings')
    page = page(:earnings)
    puts "  Last announced #{page[:last_earnings_announcement_date]}; next #{overview[:next_earnings_announcement_date].to_s.then { it.empty? ? 'not set' : it }}"
    rows = newest(page[:quarterly_fundamentals]).map do |q|
      [day(q[:timestamp]), big(q[:revenue]), big(q[:earnings]), pct(q[:net_margin]), money(q[:earnings_per_share])]
    end
    table(%w[Quarter Revenue Earnings Margin EPS], rows)
  end

  def revenue
    heading('Revenue history (yearly)')
    page = page(:revenue)
    rows = Array(page[:yearly_revenue_history]).map { [it[:period_timestamp]&.year, big(it[:revenue])] }
    table(%w[Year Revenue], limit(rows))
    puts "  (#{Array(page[:quarterly_revenue_history]).size} quarters of quarterly revenue also on the page)"
  end

  def statistics
    heading('Company statistics')
    stats = page(:statistics)[:statistics].to_h
    stats[:key_facts].to_h.each { |key, value| puts "  #{key.to_s.tr('_', ' ').capitalize}: #{value}" }
    Array(stats[:sections]).each do |sec|
      puts "  #{sec[:title]}:"
      Array(sec[:cards]).each { puts "    #{card_line(it)}" }
    end
  end

  # A statistics card: a fact card's text, or a chart card's title and the
  # latest value of each series.
  def card_line(card)
    return "#{card[:content]} (source: #{card[:source_name]})" if card[:content]

    chart  = card[:chart].to_h
    label  = Array(chart.dig(:x_axis, :data)).last
    series = Array(chart.dig(:y_axis, :series)).map { "#{it[:name]} #{big(Array(it[:data]).last)}" }
    "#{card[:title]}#{" (#{label})" if label}#{": #{series.first(6).join(', ')}" unless series.empty?}"
  end

  # --- news, peers, ranking ----------------------------------------------------

  def news
    heading('News')
    Array(overview[:news]).first(@rows || 30).each do |item|
      puts "  #{day(item[:published_at])}  #{item[:title]} (#{item[:source_name]})"
    end
  end

  def peers
    heading("Industry peers (#{overview.dig(:industry, :companies_count)} companies)")
    rows = Array(overview[:industry_companies]).map do |c|
      [c[:ticker], c[:zen_rating_grade], big(c[:market_cap]), number(c[:price_earnings_ratio]), pct(c[:price_change1d])]
    end
    table(%w[Ticker Zen MarketCap P/E Day], rows)
    best = Array(overview[:zen_rating_industry_companies]).map { "#{it[:ticker]} (#{it[:zen_rating_grade]})" }
    puts "  Best Zen Ratings in the industry: #{best.join(', ')}" unless best.empty?
  end

  def analyst_ranking
    heading('Site-wide analyst ranking (top 5)')
    page = zen.analysts(1)
    rows = Array(page[:analysts]).first(5).map do |a|
      [a[:ranking], a[:name], a[:primary_sector_name], a[:rating_count], pct(a[:win_rate]), pct(a[:avg_return])]
    end
    table(%w[Rank Analyst Sector Ratings WinRate AvgReturn], rows)
    puts "  #{page.dig(:table, :total_rows)} analysts ranked."
  end

  # --- --raw -------------------------------------------------------------------

  def dump
    pages = PAGES.to_h { [it, page(it).props] }
    puts JSON.pretty_generate(company: @company.to_h, pages: pages)
  end

  # Rows newest first, by :timestamp.
  def newest(rows) = Array(rows).sort_by { it[:timestamp] || Time.at(0) }.reverse
end

exit(ZenDemo.run(ARGV)) if $PROGRAM_NAME == __FILE__
