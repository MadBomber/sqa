# lib/sqa/strategy.rb

# Framework for managing and executing trading strategies.
# Strategies are pluggable modules that generate buy/sell/hold signals.
#
# @example Basic usage
#   strategy = SQA::Strategy.new
#   strategy.add(SQA::Strategy::RSI)
#   strategy.add(SQA::Strategy::MACD)
#   signals = strategy.execute(vector)  # => [:buy, :hold]
#
# @example Auto-loading strategies (requires the files; register with #add)
#   strategy = SQA::Strategy.new
#   strategy.auto_load(except: [:common, :random])
#
class SQA::Strategy
  # @!attribute [rw] strategies
  #   @return [Array<Method>] Collection of strategy trade methods
  attr_accessor :strategies

  # Creates a new Strategy instance with an empty strategies collection.
  def initialize
    @strategies = []
  end

  # Adds a trading strategy to the collection.
  # Strategies must be either a Class with a .trade method or a Method object.
  #
  # @param a_strategy [Class, Method] Strategy to add
  # @return [Array<Method>] Updated strategies collection
  # @raise [BadParameterError] If strategy is not a Class or Method
  #
  # @example Adding a class-based strategy
  #   strategy.add(SQA::Strategy::RSI)
  #
  # @example Adding a method directly
  #   strategy.add(MyModule.method(:custom_trade))
  #
  def add(a_strategy)
    @strategies << trade_method_for(a_strategy)
  end

  # Executes all registered strategies with the given data vector.
  #
  # @param v [OpenStruct] Data vector containing indicator values and prices
  # @return [Array<Symbol>] Array of signals (:buy, :sell, or :hold) from each strategy
  #
  # @example
  #   vector = OpenStruct.new(rsi: 25, prices: prices_array)
  #   signals = strategy.execute(vector)  # => [:buy, :hold, :sell]
  #
  def execute(v)
    # NOTE: Could be parallelized with Parallel gem for large strategy sets
    @strategies.map { |signal| signal.call(v) }
  end

  # Auto-loads strategy files from the strategy directory. This only loads
  # the classes; it does not #add them to this instance.
  #
  # @param except [Array<Symbol>] Strategy names to exclude (default: [:common];
  #   passing a list replaces the default, so include :common to keep skipping it)
  # @param only [Array<Symbol>] If provided, only load these strategies
  # @return [nil]
  #
  # @example Load all except random
  #   strategy.auto_load(except: [:common, :random])
  #
  # @example Load only specific strategies
  #   strategy.auto_load(only: [:rsi, :macd])
  #
  def auto_load(except: [:common], only: [])
    except = normalize_names(except)
    only   = normalize_names(only)

    strategy_files.each do |child|
      basename = strategy_basename(child)
      load_strategy_file(child, basename) if loadable?(basename, except, only)
    end

    nil
  end

  # Returns all available strategy classes in the SQA::Strategy namespace.
  #
  # @return [Array<Class>] Array of strategy classes
  #
  # @example
  #   SQA::Strategy.new.available
  #   # => [SQA::Strategy::RSI, SQA::Strategy::MACD, ...]
  #
  def available
    ObjectSpace.each_object(Class).select do |klass|
      klass.name&.start_with?("SQA::Strategy::")
    end
  end

  private

  # The callable trade method for a strategy Class, or the Method itself.
  #
  # @raise [BadParameterError] If strategy is not a Class or Method
  def trade_method_for(a_strategy)
    case a_strategy
    when Class  then a_strategy.method(:trade)
    when Method then a_strategy
    else raise BadParameterError
    end
  end

  # Strategy names as lowercase Strings.
  def normalize_names(names)
    Array(names).map { |name| name.to_s.downcase }
  end

  # Ruby source files in the strategy directory.
  def strategy_files
    (Pathname.new(__dir__) + "strategy").children.select { |child| child.extname.downcase == ".rb" }
  end

  # Lowercase file name without its extension(s).
  def strategy_basename(path)
    path.basename.to_s.split('.').first.downcase
  end

  # Is +basename+ allowed by the except/only filters?
  def loadable?(basename, except, only)
    return false if except.include?(basename)

    only.empty? || only.include?(basename)
  end

  def load_strategy_file(path, basename)
    print "loading #{basename} ... "
    load path
    puts "done"
  end
end

require_relative 'strategy/common'
require_relative 'strategy/consensus'
require_relative 'strategy/ema'
require_relative 'strategy/mp'
require_relative 'strategy/mr'
require_relative 'strategy/random'
require_relative 'strategy/rsi'
require_relative 'strategy/sma'
require_relative 'strategy/bollinger_bands'
require_relative 'strategy/macd'
require_relative 'strategy/stochastic'
require_relative 'strategy/volume_breakout'
require_relative 'strategy/kbs_strategy'
