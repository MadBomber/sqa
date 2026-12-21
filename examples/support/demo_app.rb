# frozen_string_literal: true

# Shared by the data source demos (examples/11_*.rb onward): the command line
# (one TICKER, --rows, -h/--help, extra options per demo) and plain-text
# report formatting. Not part of the sqa gem.

$LOAD_PATH.unshift(File.expand_path('../../lib', __dir__))
require 'optparse'
require 'sqa'

# Plain-text report formatting: headings, aligned tables, numbers.
module DemoFormat
  SCALES = [[1e12, 'T'], [1e9, 'B'], [1e6, 'M'], [1e3, 'K']].freeze

  def heading(title)
    puts "\n== #{title} #{'=' * [4, 70 - title.size].max}"
  end

  # Prints rows under headers in aligned columns.
  def table(headers, rows)
    return puts('  (none)') if rows.empty?

    cells  = [headers, *rows].map { |row| row.map(&:to_s) }
    widths = cells.transpose.map { |col| col.map(&:size).max }
    cells.each_with_index do |row, index|
      puts "  #{row.each_with_index.map { |cell, i| cell.ljust(widths[i]) }.join('  ').rstrip}"
      puts "  #{widths.map { '-' * it }.join('  ')}" if index.zero?
    end
  end

  # Prints label: value pairs, labels aligned.
  def pairs(list)
    return puts('  (none)') if list.empty?

    width = list.map { it.first.to_s.size }.max
    list.each { |label, value| puts "  #{label.to_s.ljust(width)}  #{value}" }
  end

  # The first @rows rows, or all of them when @rows is nil.
  def limit(rows) = @rows ? rows.first(@rows) : rows

  def wrap(text, width = 78) = text.to_s.gsub(/(.{1,#{width}})(\s+|\z)/, "\\1\n").lines.map { "  #{it}" }.join

  # A Time, a Date, an ISO date String, or epoch milliseconds, as a Date.
  def day(value)
    case value
    when Integer then Time.at(value / 1000).utc.to_date
    when String then Date.parse(value)
    else value&.to_date
    end
  rescue Date::Error
    value
  end

  def money(value) = value.nil? ? '' : format('%.2f', value)

  def number(value) = value.nil? ? '' : format('%.2f', value)

  # A fraction as a percentage: 0.081 => "8.1%".
  def pct(value) = value.nil? ? '' : format('%.1f%%', value * 100)

  # A large number with a scale suffix: 1.62e9 => "1.62B".
  def big(value)
    return '' if value.nil?

    scale, suffix = SCALES.find { |(size, _)| value.abs >= size }
    scale ? format('%.2f%s', value / scale, suffix) : value.round(2).to_s
  end

  # snake_case or camelCase => "Words like this".
  def label(key) = key.to_s.gsub(/([a-z\d])([A-Z])/, '\1 \2').tr('_', ' ').downcase.capitalize
end

# A one-ticker demo: parses the command line, then runs #report. A subclass
# defines USAGE, #report, and optionally .add_options for its own options.
class DemoApp
  include DemoFormat

  # @param argv [Array<String>]
  # @return [Integer] exit status
  def self.run(argv)
    options = defaults.merge(rows: 10)
    parser  = OptionParser.new do |opts|
      opts.on('-n', '--rows N', Integer) { options[:rows] = it }
      opts.on('-h', '--help') { options[:help] = true }
      add_options(opts, options)
    end
    ticker = parser.parse(argv).first
    return usage if options[:help] || ticker.nil?

    new(ticker, **options.except(:help)).show
  rescue OptionParser::ParseError => e
    $stderr.puts "#{e.message}\n\n"
    usage(1)
  end

  # @return [Hash] the subclass's own option defaults
  def self.defaults = {}

  # Adds the subclass's own options to the parser.
  def self.add_options(_opts, _options); end

  # @return [Integer]
  def self.usage(status = 0)
    puts self::USAGE
    status
  end

  def initialize(ticker, rows:, **options)
    @ticker  = ticker.upcase
    @rows    = rows.positive? ? rows : nil
    @options = options
  end

  # @return [Integer] exit status
  def show
    report
    0
  rescue ApiError, SQA::DataFetchError, SQA::ConfigurationError => e
    $stderr.puts "#{self.class::SOURCE}: #{e.message}"
    1
  end

  private

  # Prints one section, or why it could not be read, so one failure does not
  # stop the rest.
  def section(name, title = label(name))
    send(name)
  rescue ApiError => e
    heading(title)
    puts "  (not available: #{e.message})"
  end

  def disclaimer
    puts "\nAn educational tool: none of this is investment advice."
  end
end
