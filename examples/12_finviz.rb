#!/usr/bin/env ruby
# frozen_string_literal: true

# 12_finviz.rb
#
# SQA::Finviz: everything Finviz's public quote page shows about one stock,
# read with ONE request (no API key).
#
#   1. Read the quote page into an SQA::Finviz::Quote
#   2. Print the company, its categories and description
#   3. Print all ~84 snapshot figures, grouped: valuation, income and margins,
#      EPS and growth, dividend, balance sheet, ownership and short interest,
#      performance, technicals, trading, analysts
#   4. Print the analyst rating changes, insider transactions, news, peers
#      and the ETFs that hold it
#
# Run it from the repository root (or directly: it is executable):
#   bundle exec ruby examples/12_finviz.rb TICKER [options]
#
# Figures are shown as Finviz formats them ("1.75B", "15.98%", "-" for none);
# Quote#number(key) reads one as a Float. Quotes are delayed.
#
# NOTE: SQA is an educational tool, NOT production trading software. None of
# this is investment advice.

require_relative 'support/demo_app'

# Prints one ticker's Finviz quote page, section by section.
class FinvizDemo < DemoApp
  SOURCE = 'Finviz'
  USAGE  = <<~USAGE
    Usage: 12_finviz.rb TICKER [options]

    Shows everything SQA::Finviz reads from Finviz's quote page for one stock:
    company, sector, industry, country, size, exchange and description; all
    the snapshot figures (valuation, margins, EPS and growth, dividend, balance
    sheet, ownership and short interest, performance, technicals, trading,
    analyst recommendation and target); analyst rating changes, insider
    transactions with their SEC filings, news headlines, peers, and the ETFs
    that hold the stock.

    Options:
      -n, --rows N   rows to show in long tables (default 10; 0 = all)
      -h, --help     show this help

    Examples:
      bundle exec ruby examples/12_finviz.rb AAPL
      bundle exec ruby examples/12_finviz.rb DJT --rows 0

    One request to finviz.com; no API key. Figures are delayed.
    An educational tool: none of this is investment advice.
  USAGE

  # Snapshot keys by group, each with its label on Finviz's page.
  GROUPS = {
    'Valuation' => {
      market_cap: 'Market cap', enterprise_value: 'Enterprise value', p_e: 'P/E', forward_p_e: 'Forward P/E',
      peg: 'PEG', p_s: 'P/S', p_b: 'P/B', p_c: 'P/Cash', p_fcf: 'P/Free cash flow', ev_ebitda: 'EV/EBITDA',
      ev_sales: 'EV/Sales', book_sh: 'Book/share', cash_sh: 'Cash/share'
    },
    'Income and margins' => {
      sales: 'Sales', income: 'Income', gross_margin: 'Gross margin', oper_margin: 'Operating margin',
      profit_margin: 'Profit margin', roa: 'ROA', roe: 'ROE', roic: 'ROIC', employees: 'Employees'
    },
    'EPS and growth' => {
      eps_ttm: 'EPS (ttm)', eps_this_y: 'EPS growth this year', eps_next_y: 'EPS next year',
      eps_next_y_growth: 'EPS growth next year', eps_next_q: 'EPS next quarter', eps_next_5y: 'EPS growth next 5Y',
      eps_past_3_5y: 'EPS growth past 3/5Y', sales_past_3_5y: 'Sales growth past 3/5Y',
      eps_y_y_ttm: 'EPS Y/Y (ttm)', sales_y_y_ttm: 'Sales Y/Y (ttm)', eps_q_q: 'EPS Q/Q', sales_q_q: 'Sales Q/Q',
      eps_sales_surpr: 'EPS/Sales surprise', earnings: 'Earnings date'
    },
    'Dividend' => {
      dividend_ttm: 'Dividend (ttm)', dividend_est: 'Dividend estimate', dividend_ex_date: 'Ex-dividend date',
      dividend_gr_3_5y: 'Dividend growth 3/5Y', payout: 'Payout ratio'
    },
    'Balance sheet' => {
      quick_ratio: 'Quick ratio', current_ratio: 'Current ratio', debt_eq: 'Debt/Equity', lt_debt_eq: 'LT debt/Equity'
    },
    'Ownership and short interest' => {
      shs_outstand: 'Shares outstanding', shs_float: 'Shares float', insider_own: 'Insider ownership',
      insider_trans: 'Insider transactions (6m)', inst_own: 'Institutional ownership',
      inst_trans: 'Institutional transactions (3m)', short_float: 'Short float', short_ratio: 'Short ratio (days)',
      short_interest: 'Short interest', option_short: 'Optionable / shortable'
    },
    'Performance' => {
      perf_week: 'Week', perf_month: 'Month', perf_quarter: 'Quarter', perf_half_y: 'Half year', perf_ytd: 'Year to date',
      perf_year: 'Year', perf_3y: '3 years', perf_5y: '5 years', perf_10y: '10 years'
    },
    'Technicals' => {
      sma20: 'vs SMA20', sma50: 'vs SMA50', sma200: 'vs SMA200', high_52w: '52-week high', low_52w: '52-week low',
      rsi_14: 'RSI (14)', atr_14: 'ATR (14)', volatility: 'Volatility (week, month)', beta: 'Beta'
    },
    'Trading' => {
      price: 'Price', prev_close: 'Previous close', change_percent: 'Change', volume: 'Volume',
      avg_volume: 'Average volume', rel_volume: 'Relative volume', trades: 'Trades'
    },
    'Analysts' => { recom: 'Recommendation (1 buy .. 5 sell)', target_price: 'Target price' }
  }.freeze

  private

  def report
    @quote = SQA::Finviz.quote(@ticker)
    header
    GROUPS.each { |title, keys| snapshot_group(title, keys) }
    others
    %i[ratings insider_trades news related].each { section(it) }
    disclaimer
  end

  def header
    cats = @quote.categories
    puts <<~HEADER
      #{@quote.company} (#{@quote.ticker}) -- Finviz, read #{@quote.fetched_at.strftime('%Y-%m-%d %H:%M')}
      https://finviz.com/stock?t=#{@quote.ticker}
      #{%i[sector industry country cap exchange].map { "#{label(it)}: #{cats[it]}" }.join('   ')}
      Index: #{@quote.snapshot[:index]}   IPO: #{@quote.snapshot[:ipo]}

    HEADER
    puts wrap(@quote.description)
  end

  def snapshot_group(title, keys)
    heading(title)
    pairs(keys.filter_map { |key, text| [text, @quote.snapshot[key]] if @quote.snapshot.key?(key) })
  end

  # Snapshot figures no group names (a new Finviz field shows up here).
  def others
    known = GROUPS.values.flat_map(&:keys) + %i[index ipo]
    rest  = @quote.snapshot.except(*known)
    return if rest.empty?

    heading('Other figures')
    pairs(rest.map { |key, value| [key, value] })
  end

  def ratings
    heading("Analyst rating changes (#{@quote.ratings.size})")
    rows = @quote.ratings.map { it.values_at(:date, :action, :analyst, :rating_change, :price_target, :implied_upside) }
    table(%w[Date Action Analyst Rating Target Upside], limit(rows))
  end

  def insider_trades
    trades = @quote.insider_trades
    heading("Insider transactions (#{trades.size})")
    rows = trades.map do |t|
      [t[:date], t[:insider], t[:relationship], t[:transaction], money(t[:cost]), big(t[:shares]), big(t[:value]),
       big(t[:shares_total])]
    end
    table(%w[Date Insider Relationship Transaction Cost Shares Value Holds], limit(rows))
    puts "  Filings: SEC Form 4 links are in each trade's :filing_url (latest: #{trades.first[:filing_url]})" if trades.any?
  end

  def news
    heading("News (#{@quote.news.size} headlines)")
    limit(@quote.news).each { puts "  #{it[:date]} #{it[:time]}  #{it[:headline]} (#{it[:source]})" }
  end

  def related
    heading('Peers and ETFs')
    pairs([['Peers', @quote.peers.join(', ')], ['Held by ETFs', @quote.held_by.join(', ')]])
  end
end

exit(FinvizDemo.run(ARGV)) if $PROGRAM_NAME == __FILE__
