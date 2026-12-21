#!/usr/bin/env ruby
# frozen_string_literal: true

# 18_named_screens.rb
#
# SQA::Screener.named: run stock screens saved by name in a screens.yml
# file and show how each one works.
#
#   1. Read the screens file: examples/screens.yml beside this script (three
#      SMA screens), or the file given with --file, such as your own
#      ~/.config/sqa/screens.yml
#   2. For each screen asked for, show what it looks for: its description,
#      its SQL condition and ordering, and the columns the screener computes
#      for it (prices and TA-Lib indicators named in the condition)
#   3. Run it over every ticker in the market store and print the matches
#      with those columns, then a summary of every screen run
#
# Run it from the repository root (or directly: it is executable):
#   bundle exec ruby examples/18_named_screens.rb all
#   bundle exec ruby examples/18_named_screens.rb golden_cross above_200_day_sma
#
# Reads prices from your configured market store (SQA.config.data_dir, the
# sqa.db your other SQA programs use) and never writes to it, so it needs no
# network and no API key. A screen finds tickers whose numbers match.
#
# NOTE: SQA is an educational tool, NOT production trading software. None of
# this is investment advice.

require_relative 'support/demo_app'

# Runs named screens from a screens file and reports each one.
class NamedScreensDemo
  include DemoFormat

  # The demo screens file shipped beside this script.
  SCREENS = File.join(__dir__, 'screens.yml')

  USAGE = <<~USAGE.freeze
    Usage: 18_named_screens.rb all | SCREEN... [options]

    Runs stock screens saved by name in a screens file and shows how each works:
    what it looks for, the SQL condition and ordering, the columns computed
    for it (prices and TA-Lib indicators named in the condition), and the
    tickers in your market store that match, with those columns.

    Arguments:
      all           run every screen in the file, then summarize them
      SCREEN...     run only the screens named (see --list)

    Options:
      -l, --list         list the screens in the file and exit
      -n, --rows N       matches to show per screen (default 5; 0 = all)
      -d, --as-of DATE   screen as of an earlier date (YYYY-MM-DD)
      -f, --file PATH    the screens file (default examples/screens.yml, three
                         SMA screens; your own is #{SQA::Screener::Library.default_path})
      -h, --help         show this help

    Examples:
      bundle exec ruby examples/18_named_screens.rb all
      bundle exec ruby examples/18_named_screens.rb golden_cross above_200_day_sma --rows 10
      bundle exec ruby examples/18_named_screens.rb pullback_to_50_day_sma --as-of 2026-12-01
      bundle exec ruby examples/18_named_screens.rb --list
      bundle exec ruby examples/18_named_screens.rb all --file ~/.config/sqa/screens.yml

    Reads your configured sqa.db (never writes it); no network, no API key.
    An educational tool: none of this is investment advice.
  USAGE

  # Errors go to $stderr.puts, not warn: RUBYOPT=-W0 silences Kernel#warn here.

  # What one screen run found, for the summary.
  Outcome = Data.define(:name, :matches, :seconds)

  # @param argv [Array<String>]
  # @return [Integer] exit status
  def self.run(argv)
    options = { rows: 5, path: SCREENS }
    names   = parser(options).parse(argv)
    return usage if options[:help] || (names.empty? && !options[:list])

    new(**options.except(:help)).show(names)
  rescue OptionParser::ParseError => e
    $stderr.puts "#{e.message}\n\n"
    usage(1)
  end

  # @param options [Hash] filled in as the options are parsed
  # @return [OptionParser]
  def self.parser(options)
    OptionParser.new do |opts|
      opts.on('-l', '--list') { options[:list] = true }
      opts.on('-n', '--rows N', Integer) { options[:rows] = it }
      opts.on('-d', '--as-of DATE') { options[:as_of] = it }
      opts.on('-f', '--file PATH') { options[:path] = it }
      opts.on('-h', '--help') { options[:help] = true }
    end
  end

  # @return [Integer]
  def self.usage(status = 0)
    puts USAGE
    status
  end

  # @param rows [Integer] matches shown per screen; 0 for all
  # @param path [String, Pathname] the screens file
  # @param as_of [String, nil] the date screened; nil for the latest bars
  # @param list [Boolean] list the screens instead of running them
  def initialize(rows:, path:, as_of: nil, list: false)
    @rows  = rows.positive? ? rows : nil
    @path  = path
    @as_of = as_of
    @list  = list
  end

  # @param names [Array<String>] screen names, or ["all"]
  # @return [Integer] exit status
  def show(names)
    library = SQA::Screener::Library.new(@path)
    return list(library) if @list

    SQA.init
    wanted   = names == ['all'] ? library.names : names
    outcomes = wanted.map { screen(library.fetch(it)) }
    summary(outcomes) if outcomes.size > 1
    disclaimer
    0
  rescue ArgumentError, KeyError => e
    $stderr.puts e.message
    1
  end

  private

  # Prints every screen's name and description.
  def list(library)
    heading("#{library.names.size} screens in #{library.path}")
    pairs(library.names.map { [it, library.fetch(it).description] })
    0
  end

  # Explains one screen, runs it and prints its matches.
  #
  # @param saved [SQA::Screener::Screen]
  # @return [Outcome]
  def screen(saved)
    screener = saved.screener(as_of: @as_of)
    heading(saved.name)
    puts wrap(saved.description)
    pairs(recipe(saved, screener))
    started = Time.now
    rows    = screener.run
    seconds = Time.now - started
    matches(rows, screener, seconds)
    Outcome.new(name: saved.name, matches: rows.size, seconds:)
  end

  # How the screen is built: the keywords it saved and the columns the
  # screener computes from them.
  def recipe(saved, screener)
    [
      ['where', saved.where || '(every ticker)'],
      ['order', saved.order],
      ['limit', saved.limit],
      ['computes', screener.columns.map(&:name).join(' ')]
    ].reject { it.last.nil? }
  end

  # Prints how many tickers matched and the first of them.
  def matches(rows, screener, seconds)
    as_of = rows.first&.fetch('timestamp')
    puts format("\n  %<count>d matched in %<seconds>.2fs%<date>s", count: rows.size, seconds:,
                                                                   date: as_of ? ", as of #{as_of}" : '')
    return if rows.empty?

    names = screener.columns.map(&:name)
    table(['ticker', *names], limit(rows).map { |row| [row['ticker'].upcase, *row.values_at(*names).map { cell(it) }] })
    puts "  ... and #{rows.size - @rows} more" if @rows && rows.size > @rows
  end

  # A computed value for the table: large numbers scaled, the rest to two places.
  def cell(value)
    return '' if value.nil?
    return big(value) if value.abs >= 100_000

    value.is_a?(Integer) ? value.to_s : number(value)
  end

  # Prints one line per screen run: its name, matches and time.
  def summary(outcomes)
    heading("Summary: #{outcomes.size} screens, #{outcomes.sum(&:matches)} matches")
    table(%w[screen matched seconds], outcomes.map { [it.name, it.matches, format('%.2f', it.seconds)] })
  end

  def disclaimer
    puts "\nAn educational tool: none of this is investment advice."
  end
end

exit(NamedScreensDemo.run(ARGV)) if $PROGRAM_NAME == __FILE__
