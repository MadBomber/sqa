#!/usr/bin/env ruby
# frozen_string_literal: true

# 17_maintenance_mode.rb
#
# A bit of fun: the library is offline for maintenance, and says so forever.
# Every 4 seconds a new notice clears the window, giving SQA a new name
# built from a random word for each letter (Squirrels Quantifying Acorns,
# Sadly Quarterly Anxiety, ...) and a new excuse. Ctrl-C stops it.
#
# Run it from the repository root (or directly: it is executable). It takes
# no arguments:
#   bundle exec ruby examples/17_maintenance_mode.rb
#
# Needs nothing: no sqa, no network, no API key. The library really is
# offline here.

require 'io/console'

# Makes up a name for S-Q-A, one random word per letter.
module SqaNames
  WORDS = {
    s: %w[Simple Statistical Systematic Strategic Squirrels Suspiciously Somewhat
          Sadly Speculative Spreadsheets Shorts Screaming Sleepy Serious Sideways],
    q: %w[Qualitative Quantitative Quote Quotient Quest Quietly Quaint Quarterly
          Questionable Quick Quantifying Quirky Querulous Quixotic Queasy],
    a: %w[Analysis Analyzer Assessment Auditor Apparatus Advisor Algorithms Astrology
          Acorns Answers Anxiety Accumulation Anomalies Accountants Abacus]
  }.freeze

  module_function

  # One name, e.g. "Squirrels Quantifying Acorns".
  def generate(rng = Random.new)
    WORDS.values.map { it.sample(random: rng) }.join(' ')
  end
end

# Builds the maintenance reply for one request.
module MaintenanceNotice
  EXCUSES = [
    'Our candlesticks are being re-waxed.',
    'The moving averages have stopped moving.',
    'A support level gave way and we are waiting for the plumber.',
    'The RSI is overbought on coffee.',
    'Our backtest went back too far and has not returned.',
    'The crystal ball is out for polishing.',
    'An analyst downgraded the server to Hold.',
    'The bulls and the bears are in mediation.',
    'Our Bollinger Bands are on tour.',
    'The golden cross was returned for a full refund.',
    'A dead cat bounced into the server room.',
    'The head and shoulders pattern pulled a muscle.',
    'Our stop-loss order stopped everything.',
    'The MACD histogram is having a low bar day.',
    'Someone shorted the power supply.',
    'The trend is our friend, and our friend is on vacation.',
    'The market makers are still making the market.',
    'Our circuit breaker took the afternoon off.',
    'The stochastic oscillator will not stop oscillating.',
    'Every indicator is lagging, including the staff.',
    'The double bottom needs a double espresso.',
    'We are waiting for a confirmation candle to confirm the confirmation.',
    'The random walk wandered off.',
    'Our Fibonacci retracement is retracing its steps.',
    'The dividends were reinvested in snacks.',
    'TA-Lib is in the lab, being tested.',
    'The ticker tape is being rewound.',
    'Volatility is up, and so is the hold music.',
    'Our portfolio is rebalancing, and so is the office chair.',
    'The cup and handle broke; only the handle was saved.',
    'The bid and the ask have stopped speaking to each other.',
    'A black swan nested in the data center.'
  ].freeze

  # What one reply says.
  Notice = Data.define(:name, :excuse)

  module_function

  def random(rng = Random.new)
    Notice.new(name: SqaNames.generate(rng), excuse: EXCUSES.sample(random: rng))
  end
end

# Draws a Notice as a framed card.
#
# Built for a high-contrast terminal: the words stay in the terminal's own
# text color (bold), and the only color is bright yellow on the frame,
# never behind the text. The card fits the terminal's width and
# wraps the words to it; without color (a pipe, or NO_COLOR) the same card
# is drawn with no escape codes.
module Card
  YELLOW = "\e[93m"
  BOLD   = "\e[1m"
  RESET  = "\e[0m"
  TAPE   = '▚'
  TITLE  = 'OFFLINE FOR MAINTENANCE'
  MAX_WIDTH = 64
  MIN_WIDTH = 24

  # Draws the pieces of a card `width` columns wide, in color or not.
  Pen = Data.define(:width, :color) do
    # @return [Integer] the columns between the frame's side bars and padding
    def inner = width - 4

    # @return [String] text wrapped in the escape codes, when drawing in color
    def paint(text, codes) = color ? "#{codes}#{text}#{RESET}" : text

    # @return [String] a full-width band of caution tape
    def tape = paint(TAPE * width, YELLOW)

    # @return [String] a full-width frame line: left corner, fill, right corner
    def frame(left, fill, right) = paint(left + (fill * (width - 2)) + right, YELLOW)

    # @return [String] one line of bold text between the frame's side bars
    def row(text) = paint('║ ', YELLOW) + paint(text.ljust(inner), BOLD) + paint(' ║', YELLOW)
  end

  module_function

  # @param notice [MaintenanceNotice::Notice]
  # @param width [Integer] the card's full width in columns
  # @param color [Boolean] whether to emit ANSI escape codes
  # @return [String] the card, one line per row
  def render(notice, width:, color:)
    pen = Pen.new(width:, color:)
    [
      pen.frame('╔', '═', '╗'),
      *centered(TITLE, pen.inner).map { pen.row(it) },
      pen.frame('╟', '─', '╢'),
      *body(notice, pen.inner).map { pen.row(it) },
      pen.frame('╚', '═', '╝')
    ].join("\n")
  end

  # The card's rows below the title, each at most `inner` columns.
  def body(notice, inner)
    [
      '',
      *centered('SQA, known today as', inner),
      *centered(notice.name, inner),
      '',
      *centered(notice.excuse, inner),
      ''
    ]
  end

  # @return [Array<String>] the text wrapped to `width`, each line centered
  def centered(text, width) = wrap(text, width).map { it.center(width).rstrip }

  # Breaks text into lines of at most `width` columns at spaces, splitting
  # any word longer than a whole line.
  #
  # @return [Array<String>]
  def wrap(text, width)
    words = text.split.flat_map { it.scan(/.{1,#{width}}/) }
    words.each_with_object([+'']) do |word, lines|
      line = lines.last
      if line.empty? then line << word
      elsif line.size + 1 + word.size <= width then line << ' ' << word
      else lines << word.dup
      end
    end
  end

  # @param screen [Screen, nil] the terminal, or nil when not writing to one
  # @return [Integer] the card width: the terminal's width (or $COLUMNS),
  #   kept between MIN_WIDTH and MAX_WIDTH
  def width_for(screen)
    columns = screen ? screen.cols : ENV.fetch('COLUMNS', MAX_WIDTH).to_i
    columns.clamp(MIN_WIDTH, MAX_WIDTH)
  end

  # @param out [IO]
  # @return [Boolean] true for a terminal, unless NO_COLOR is set
  def color_for?(out) = out.tty? && !ENV.key?('NO_COLOR')
end

# The terminal window: clears it and centers the cards in it, across and down.
Screen = Data.define(:rows, :cols)

class Screen
  HIDE_CURSOR = "\e[?25l"
  SHOW_CURSOR = "\e[?25h"

  # Erase the terminal's scrollback (saved lines).
  ERASE_SCROLLBACK = "\e[3J"

  # Runs the system's `clear` command on `out`, then erases the scrollback
  # once more. `clear` erases the scrollback before it clears the window,
  # and iTerm2 saves the window's lines into the scrollback as it clears
  # them, so without the second erase the card just cleared away would stay
  # in the terminal's history.
  #
  # @param out [IO]
  # @return [void]
  def self.clear(out)
    out.flush
    system('clear', out:)
    out.print(ERASE_SCROLLBACK)
    out.flush
  end

  # @param out [IO]
  # @return [Screen, nil] the terminal's size, or nil when `out` is not one
  def self.of(out)
    return nil unless out.tty?

    rows, cols = out.winsize
    new(rows:, cols:)
  rescue SystemCallError, NoMethodError
    nil
  end

  # @param text [String] the lines to show, each at most `width` columns
  # @param width [Integer] the widest line's width
  # @return [String] the text, for a just-cleared window: indented to the
  #   middle of the window and pushed down to its middle, keeping the last
  #   line clear so the closing newline never scrolls the window (no
  #   padding when the text does not fit)
  def layout(text, width)
    lines  = text.lines(chomp: true)
    indent = ' ' * [(cols - width) / 2, 0].max
    top    = [(rows - 1 - lines.size) / 2, 0].max
    body   = lines.map { it.empty? ? it : indent + it }
    "#{"\n" * top}#{body.join("\n")}\n"
  end
end

# Shows a new maintenance notice every few seconds, forever (Ctrl-C stops it).
class MaintenanceModeDemo
  PAUSE = 4 # seconds each notice stays up

  # @param out [IO] where the notices go
  # @param rng [Random] picks the names and excuses
  # @param pause [Numeric] seconds between notices
  def initialize(out: $stdout, rng: Random.new, pause: PAUSE)
    @out   = out
    @rng   = rng
    @pause = pause
  end

  # Shows notices until interrupted. On a terminal {Screen.clear} runs
  # before each one and the cursor is hidden; Ctrl-C is trapped to clear the
  # last card away and show the cursor before exiting.
  #
  # @return [Integer] the exit status
  def run
    return cycle unless @out.tty?

    trap_exit
    @out.print(Screen::HIDE_CURSOR)
    cycle { Screen.clear(@out) }
  end

  # On a terminal, Ctrl-C (or a kill) clears the last card away, shows the
  # cursor again and exits.
  #
  # @return [void]
  def trap_exit
    %w[INT TERM].each do |signal|
      Signal.trap(signal) do
        finish
        exit(0)
      end
    end
  end

  # Shows a notice every PAUSE seconds until interrupted, first yielding to
  # the block (if any) each time.
  #
  # @return [Integer] the exit status
  def cycle
    loop do
      yield if block_given?
      @out.print(notice)
      @out.flush
      sleep(@pause)
    end
  rescue Interrupt
    0
  end

  # Clears away the last card, so it never scrolls into the terminal's
  # history, and shows the cursor again.
  #
  # @return [void]
  def finish
    Screen.clear(@out)
    @out.print(Screen::SHOW_CURSOR)
    @out.flush
  end

  # One notice: on a terminal, centered in the cleared window (measured
  # afresh each time, so it follows a resized window); anywhere else, the
  # plain card followed by a blank line.
  #
  # @return [String]
  def notice
    screen = Screen.of(@out)
    width  = Card.width_for(screen)
    card   = Card.render(MaintenanceNotice.random(@rng), width:, color: Card.color_for?(@out))
    screen ? screen.layout(card, width) : "#{card}\n\n"
  end
end

exit(MaintenanceModeDemo.new.run) if $PROGRAM_NAME == __FILE__
