#!/usr/bin/env ruby
# frozen_string_literal: true

# 13_fmp.rb
#
# SQA::FMP: everything Financial Modeling Prep's company-fundamentals client
# reads about one stock.
#
#   1. The company profile and the trailing-twelve-month ratios
#   2. Key executives and the dividend history
#   3. The income statement, balance sheet and cash-flow statement, every
#      field, one column per year (or quarter)
#   4. The US Treasury yield curve (not about the stock, but sqa-fv's
#      risk-free rate comes from here)
#   5. What SQA::FMP.overview (the Hash SQA::Stock stores) makes of it
#
# Run it from the repository root (or directly: it is executable):
#   bundle exec ruby examples/13_fmp.rb TICKER [options]
#
# Needs FMP_API_KEY. The free plan allows about 250 calls a day, US listings
# only, and refuses some symbols and options with HTTP 402. A run spends 10
# calls (8 endpoints, and overview's profile and ratios again).
#
# NOTE: SQA is an educational tool, NOT production trading software. None of
# this is investment advice.

require_relative 'support/demo_app'

# Prints one ticker's FMP fundamentals, section by section.
class FmpDemo < DemoApp
  SOURCE = 'FMP'
  USAGE  = <<~USAGE
    Usage: 13_fmp.rb TICKER [options]

    Shows everything SQA::FMP reads about one stock from Financial Modeling
    Prep: the company profile, trailing-twelve-month ratios, key executives,
    dividend history, the income statement, balance sheet and cash-flow
    statement (every field), the US Treasury yield curve, and the overview
    Hash SQA::Stock stores from them.

    Options:
      -y, --years N      statement periods to show (default 5)
      -q, --quarterly    quarterly statements instead of annual (may need a paid plan)
      -n, --rows N       rows to show in long tables (default 10; 0 = all)
      -h, --help         show this help

    Examples:
      bundle exec ruby examples/13_fmp.rb AAPL
      bundle exec ruby examples/13_fmp.rb KO --years 3 --rows 0

    Requires FMP_API_KEY (free plan: ~250 calls a day, US listings). A run
    spends 10 calls. An educational tool: none of this is investment advice.
  USAGE

  STATEMENTS = { income_statement: 'Income statement', balance_sheet: 'Balance sheet',
                 cash_flow: 'Cash-flow statement' }.freeze

  # Statement fields that are labels, not figures.
  STATEMENT_META = %w[date symbol reportedCurrency cik filingDate acceptedDate fiscalYear period].freeze

  def self.defaults = { years: 5, period: 'annual' }

  def self.add_options(opts, options)
    opts.on('-y', '--years N', Integer) { options[:years] = it }
    opts.on('-q', '--quarterly') { options[:period] = 'quarter' }
  end

  private

  def fmp = SQA::FMP

  def report
    raise SQA::ConfigurationError, 'set FMP_API_KEY (a free key from financialmodelingprep.com)' if ENV['FMP_API_KEY'].to_s.empty?

    profile
    %i[ratios executives dividends].each { section(it) }
    STATEMENTS.each_key { |kind| section(kind, STATEMENTS[kind]) }
    section(:treasury_rates, 'US Treasury yields')
    section(:overview, 'SQA::FMP.overview (what SQA::Stock stores)')
    disclaimer
  end

  def profile
    data = fmp.profile(@ticker)
    raise ApiError, "FMP has no profile for #{@ticker}" if data.empty?

    puts "#{data['companyName']} (#{data['symbol']}, #{data['exchangeFullName']}) -- Financial Modeling Prep\n\n"
    puts wrap(data['description'])
    heading('Profile')
    pairs(data.except('description', 'image').map { |key, value| [label(key), profile_value(key, value)] })
  end

  def profile_value(key, value)
    return big(value) if value.is_a?(Numeric) && value.abs >= 1e6 && !key.to_s.match?(/year|cik/i)

    value
  end

  def ratios
    heading('Ratios, trailing twelve months')
    data = fmp.ratios(@ticker).except('symbol')
    pairs(data.map { |key, value| [label(key.delete_suffix('TTM')), value.is_a?(Float) ? format('%.4f', value) : value] })
  end

  def executives
    people = fmp.executives(@ticker)
    heading("Key executives (#{people.size})")
    rows = people.map { it.values_at('name', 'title', 'year_born', 'gender').push(big(it['pay'])) }
    table(%w[Name Title Born Gender Pay], limit(rows))
  end

  def dividends
    payments = fmp.dividends(@ticker)
    heading("Dividends (#{payments.size} payments)")
    rows = payments.reverse.map do |d|
      [d['date'], d['payment_date'], d['declaration_date'], money(d['dividend']), money(d['adj_dividend']),
       d['yield'] && format('%.2f%%', d['yield']), d['frequency']]
    end
    table(%w[Ex-date Paid Declared Dividend Adjusted Yield Frequency], limit(rows))
  end

  def income_statement = statement(:income_statement)

  def balance_sheet = statement(:balance_sheet)

  def cash_flow = statement(:cash_flow)

  # Every figure of one statement, one column per period, newest first.
  def statement(kind)
    periods = fmp.public_send(kind, @ticker, limit: @options[:years], period: @options[:period])
    heading("#{STATEMENTS[kind]} (#{periods.size} #{@options[:period] == 'annual' ? 'years' : 'quarters'})")
    return puts('  (none)') if periods.empty?

    puts "  Currency #{periods.first['reportedCurrency']}; filed #{periods.first['filingDate']}"
    headers = ['Field', *periods.map { "#{it['fiscalYear']} #{it['period']}" }]
    fields  = periods.first.keys - STATEMENT_META
    table(headers, fields.map { |field| [label(field), *periods.map { figure(it[field]) }] })
  end

  def figure(value) = value.is_a?(Numeric) && value.abs >= 1000 ? big(value) : value.to_s

  def treasury_rates
    rates = fmp.treasury_rates
    heading("US Treasury yields (#{rates.size} days, percent)")
    return puts('  (none)') if rates.empty?

    tenors = rates.first.keys - ['date']
    table(['Date', *tenors], limit(rates).map { |day| [day['date'], *tenors.map { day[it] }] })
  end

  def overview
    data = fmp.overview(@ticker, include_executives: false, include_dividends: false)
    heading('SQA::FMP.overview (what SQA::Stock stores; executives and dividends left out here)')
    pairs(data.except('description').map { |key, value| [key, value.is_a?(Numeric) && value.abs >= 1e6 ? big(value) : value] })
  end
end

exit(FmpDemo.run(ARGV)) if $PROGRAM_NAME == __FILE__
