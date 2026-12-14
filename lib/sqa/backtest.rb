# lib/sqa/backtest.rb
# frozen_string_literal: true

require 'date'
require 'ostruct'
require_relative 'portfolio'

class SQA::Backtest
  attr_reader :stock, :strategy, :portfolio, :results, :equity_curve, :initial_capital

  # Represents the results of a backtest
  class Results
    attr_accessor :total_return, :annualized_return, :sharpe_ratio, :max_drawdown,
                  :total_trades, :winning_trades, :losing_trades, :win_rate,
                  :average_win, :average_loss, :profit_factor,
                  :start_date, :end_date, :initial_capital, :final_value

    # Every metric starts at zero until a run fills it in.
    ZERO_METRICS = {
      total_return: 0.0, annualized_return: 0.0, sharpe_ratio: 0.0, max_drawdown: 0.0,
      total_trades: 0, winning_trades: 0, losing_trades: 0, win_rate: 0.0,
      average_win: 0.0, average_loss: 0.0, profit_factor: 0.0
    }.freeze

    def initialize
      ZERO_METRICS.each { |metric, zero| public_send("#{metric}=", zero) }
    end

    def to_h
      {
        total_return: total_return,
        annualized_return: annualized_return,
        sharpe_ratio: sharpe_ratio,
        max_drawdown: max_drawdown,
        total_trades: total_trades,
        winning_trades: winning_trades,
        losing_trades: losing_trades,
        win_rate: win_rate,
        average_win: average_win,
        average_loss: average_loss,
        profit_factor: profit_factor,
        start_date: start_date,
        end_date: end_date,
        initial_capital: initial_capital,
        final_value: final_value
      }
    end

    def summary
      <<~SUMMARY
        Backtest Results
        ================
        Period: #{start_date} to #{end_date}
        Initial Capital: $#{initial_capital.round(2)}
        Final Value: $#{final_value.round(2)}

        Performance Metrics:
        - Total Return: #{(total_return * 100).round(2)}%
        - Annualized Return: #{(annualized_return * 100).round(2)}%
        - Sharpe Ratio: #{sharpe_ratio.round(2)}
        - Maximum Drawdown: #{(max_drawdown * 100).round(2)}%

        Trade Statistics:
        - Total Trades: #{total_trades}
        - Winning Trades: #{winning_trades}
        - Losing Trades: #{losing_trades}
        - Win Rate: #{(win_rate * 100).round(2)}%
        - Average Win: $#{average_win.round(2)}
        - Average Loss: $#{average_loss.round(2)}
        - Profit Factor: #{profit_factor.infinite? ? '∞' : profit_factor.round(2)}
      SUMMARY
    end
  end

  # Value objects one run is built from.
  module Parts
    # One bar's price for the traded ticker.
    Quote = Data.define(:ticker, :price, :date) do
      # The prices argument SQA::Portfolio#value expects.
      def mark = { ticker => price }

      # Keyword arguments for SQA::Portfolio#buy / #sell of `shares` at this bar.
      def order(shares) = { shares: shares, price: price, date: date }

      # An equity-curve entry for this bar.
      def point(value) = { date: date, value: value, price: price }
    end

    # The price series one run walks over, oldest first.
    Tape = Data.define(:timestamps, :prices, :ticker) do
      def self.from(stock)
        data = stock.df.data
        new(timestamps: data["timestamp"].to_a, prices: data["adj_close_price"].to_a, ticker: stock.ticker.upcase)
      end

      # Bar indices whose dates fall inside [start_date, end_date].
      def index_range(start_date, end_date)
        start_idx = timestamps.index { |t| Date.parse(t) >= start_date } || 0
        end_idx   = timestamps.rindex { |t| Date.parse(t) <= end_date } || (timestamps.length - 1)
        start_idx..end_idx
      end

      def quote(index) = Quote.new(ticker: ticker, price: prices[index], date: Date.parse(timestamps[index]))

      # Prices up to and including bar `index`.
      def history(index) = prices[0..index]
    end

    # How much cash each buy commits: all of it (:all_cash) or a fraction,
    # net of the per-trade commission.
    Sizing = Data.define(:commission, :position_size) do
      # Whole shares a buy at `price` would take out of `cash`.
      def shares(cash, price)
        budget = position_size == :all_cash ? cash : cash * position_size
        ((budget - commission) / price).floor
      end

      # True when at least one share, plus commission, fits in `cash`.
      def affordable?(cash, price)
        count = shares(cash, price)
        count.positive? && ((count * price) + commission) <= cash
      end
    end
  end

  # Performance and trade statistics, as plain functions of their inputs.
  module Metrics
    module_function

    # Annualized Sharpe of daily `returns` (risk-free rate 0); 0.0 when they do not vary.
    def sharpe(returns)
      return 0.0 unless varies?(returns)

      avg_return = mean(returns)
      std_dev = Math.sqrt(mean(returns.map { |r| (r - avg_return)**2 }))
      std_dev.positive? ? (avg_return / std_dev) * Math.sqrt(252) : 0.0
    end

    def mean(values) = values.sum / values.size

    # True when there are returns and not all of them are zero.
    def varies?(returns) = returns.any? && returns.map { |r| r**2 }.sum.positive?

    # Fractional change from each value to the next.
    def period_returns(values) = values.each_cons(2).map { |before, after| (after - before) / before }

    # P&L per completed trade, matching buys with sells by order.
    def round_trip_pls(trades)
      buys = with_action(trades, :buy)
      with_action(trades, :sell).first(buys.size).zip(buys).map { |sell, buy| round_trip_pl(buy, sell) }
    end

    def with_action(trades, action) = trades.select { |trade| trade.action == action }

    # Profit or loss of one buy/sell pair, after both commissions.
    def round_trip_pl(buy, sell) = ((sell.price - buy.price) * sell.shares) - sell.commission - buy.commission

    # Win/loss counts, win rate, average win and loss, and profit factor of
    # completed-trade P&Ls (at least one).
    # @return [Hash{Symbol => Numeric}] keyed by Results attribute
    def trade_statistics(trade_pls)
      winning = trade_pls.select(&:positive?)
      losing  = trade_pls.select(&:negative?)
      { winning_trades: winning.size, losing_trades: losing.size, win_rate: winning.size.to_f / trade_pls.size,
        average_win: average(winning), average_loss: average(losing),
        profit_factor: profit_factor(winning.sum, losing.sum.abs) }
    end

    def average(values) = values.any? ? values.sum / values.size : 0.0

    # Gross wins over gross losses; infinite with wins and no losses.
    def profit_factor(total_wins, total_losses)
      return total_wins / total_losses if total_losses.positive?

      total_wins.positive? ? Float::INFINITY : 0.0
    end
  end

  # Which end of the stock's timestamps a missing start/end date defaults to.
  DEFAULT_DATE_EDGES = { start_date: :first, end_date: :last }.freeze

  # Signal => the private method that acts on it; anything else holds.
  SIGNAL_HANDLERS = { buy: :enter_long, sell: :exit_long }.freeze

  # Initialize a backtest
  # @param stock [SQA::Stock] Stock to backtest
  # @param strategy [SQA::Strategy, Class, #call] An SQA::Strategy instance, a strategy class
  #   responding to .trade, or a callable given the price history; each returns :buy, :sell, or :hold
  # @param start_date [Date, String] Start date for backtest
  # @param end_date [Date, String] End date for backtest
  # @param initial_capital [Float] Starting capital
  # @param commission [Float] Commission per trade
  # @param position_size [Symbol, Float] :all_cash or fraction of portfolio per trade
  def initialize(stock:, strategy:, start_date: nil, end_date: nil,
                 initial_capital: 10_000.0, commission: 0.0, position_size: :all_cash)
    @stock = stock
    @strategy = strategy
    @start_date, @end_date = backtest_dates(stock, { start_date: start_date, end_date: end_date }.compact)
    @initial_capital = initial_capital
    @sizing = Parts::Sizing.new(commission: commission, position_size: position_size)
    @portfolio = SQA::Portfolio.new(initial_cash: initial_capital, commission: commission)
    @equity_curve = [] # Track portfolio value over time
    @results = Results.new
  end

  # Run the backtest
  # @return [Results] Backtest results
  #
  # @example Run backtest with RSI strategy
  #   stock = SQA::Stock.new(ticker: 'AAPL')
  #   backtest = SQA::Backtest.new(
  #     stock: stock,
  #     strategy: SQA::Strategy::RSI,
  #     initial_capital: 10_000,
  #     commission: 1.0
  #   )
  #   results = backtest.run
  #   puts results.summary
  #   # => Total Return: 15.5%
  #   #    Sharpe Ratio: 1.2
  #   #    Max Drawdown: -8.3%
  #   #    Win Rate: 65%
  #
  # @example Backtest with custom date range
  #   backtest = SQA::Backtest.new(
  #     stock: stock,
  #     strategy: SQA::Strategy::MACD,
  #     start_date: '2023-01-01',
  #     end_date: '2023-12-31'
  #   )
  #   results = backtest.run
  #   results.total_return  # => 0.155 (15.5%)
  #
  # @example Access equity curve for plotting
  #   results = backtest.run
  #   backtest.equity_curve.each do |point|
  #     puts "#{point[:date]}: $#{point[:value]}"
  #   end
  #
  def run
    tape  = Parts::Tape.from(@stock)
    range = tape.index_range(@start_date, @end_date)
    final_position = range.reduce(nil) { |position, index| trade_day(position, index, tape) }
    exit_long(final_position, tape.quote(range.end)) # close any open position at the end of the window

    calculate_results

    @results
  end

  private

  # [start_date, end_date] as Dates; a date missing from `given` defaults to
  # the stock's first / last timestamp.
  def backtest_dates(stock, given)
    DEFAULT_DATE_EDGES.map do |key, edge|
      Date.parse(given.fetch(key) { stock.df["timestamp"].public_send(edge) }.to_s)
    end
  end

  # Generate a signal on bar `index`, act on it and record the equity.
  # @return [Symbol, nil] the position held (:long or nil) after the bar
  def trade_day(position, index, tape)
    quote    = tape.quote(index)
    position = execute_signal(generate_signal(tape.history(index)), position, quote)
    @equity_curve << quote.point(@portfolio.value(quote.mark))
    position
  end

  # Execute a buy or sell for the given signal/current position; returns
  # the resulting position (:long or nil).
  def execute_signal(signal, current_position, quote)
    handler = SIGNAL_HANDLERS[signal]
    handler ? send(handler, current_position, quote) : current_position
  end

  # Buy when flat and affordable. @return [Symbol, nil] the resulting position
  def enter_long(position, quote)
    cash  = @portfolio.cash
    price = quote.price
    return position unless position.nil? && @sizing.affordable?(cash, price)

    @portfolio.buy(quote.ticker, **quote.order(@sizing.shares(cash, price)))
    :long
  end

  # Sell the whole holding when long. @return [Symbol, nil] the resulting position
  def exit_long(position, quote)
    return position unless position == :long

    ticker = quote.ticker
    held   = @portfolio.position(ticker)
    @portfolio.sell(ticker, **quote.order(held.shares)) if held
    nil
  end

  # A strategy's #execute returns one signal per sub-strategy (SQA::Strategy)
  # or a single signal (SQA::Strategy::KBS). Either way, take the first.
  # @param signals [Array<Symbol>, Symbol, nil]
  # @return [Symbol] :buy, :sell, or :hold
  def primary_signal(signals)
    Array(signals).first || :hold
  end

  # Generate trading signal from strategy
  # @param historical_prices [Array<Float>] Price history
  # @return [Symbol] :buy, :sell, or :hold
  def generate_signal(historical_prices)
    if @strategy.respond_to?(:execute)
      # SQA::Strategy object
      primary_signal(@strategy.execute(indicator_vector(historical_prices)))
    elsif @strategy.respond_to?(:call)
      # Proc or lambda
      @strategy.call(historical_prices)
    elsif @strategy.respond_to?(:trade)
      # Strategy class
      @strategy.trade(rsi_vector(historical_prices))
    else
      :hold
    end
  end

  # Vector for a SQA::Strategy: prices plus RSI(14), SMA(20) and SMA(50)
  # when there is enough data for each.
  def indicator_vector(prices)
    rsi_vector(prices).tap do |vector|
      add_indicator(vector, :sma_20, :sma, 20)
      add_indicator(vector, :sma_50, :sma, 50)
    end
  end

  # Vector for a strategy class: prices plus RSI(14) when there is enough data.
  def rsi_vector(prices)
    OpenStruct.new(prices: prices).tap { |vector| add_indicator(vector, :rsi, :rsi, 14) }
  end

  # Set `field` to the latest SQAI `indicator` value over `period` bars,
  # unless the vector holds fewer prices than that. A failing indicator gives nil.
  def add_indicator(vector, field, indicator, period)
    prices = vector.prices
    return if prices.length < period

    vector[field] = SQAI.public_send(indicator, prices, period: period).last rescue nil
  end

  # Calculate backtest results and metrics
  def calculate_results
    populate_results_header
    @results.total_return = (@results.final_value - @initial_capital) / @initial_capital
    @results.annualized_return = calculate_annualized_return(@results.total_return)
    @results.sharpe_ratio = calculate_sharpe_ratio
    @results.max_drawdown = calculate_max_drawdown

    calculate_trade_statistics
  end

  # Populate the header fields (dates, capital) on @results
  def populate_results_header
    @results.initial_capital = @initial_capital
    @results.final_value = @equity_curve.last[:value]
    @results.start_date = @start_date
    @results.end_date = @end_date
  end

  # Annualized return derived from total return and the backtest's duration
  def calculate_annualized_return(total_return)
    days = (@end_date - @start_date).to_i
    years = days / 365.0
    return 0.0 unless years.positive?

    ((1 + total_return)**(1.0 / years)) - 1
  end

  # Sharpe ratio (simplified - assumes risk-free rate of 0)
  def calculate_sharpe_ratio = Metrics.sharpe(calculate_daily_returns)

  # Calculate daily returns from equity curve
  # @return [Array<Float>] Array of daily returns
  def calculate_daily_returns = Metrics.period_returns(@equity_curve.map { |point| point[:value] })

  # Calculate maximum drawdown

  # @return [Float] Maximum drawdown as decimal
  def calculate_max_drawdown
    peak = @equity_curve.first[:value]
    max_dd = 0.0

    @equity_curve.each do |point|
      value = point[:value]
      if value > peak
        peak = value
      else
        dd = (peak - value) / peak
        max_dd = dd if dd > max_dd
      end
    end

    max_dd
  end

  # Calculate trade statistics
  def calculate_trade_statistics
    trades = @portfolio.trade_history
    @results.total_trades = trades.count { |t| t.action == :sell }

    trade_pls = Metrics.round_trip_pls(trades)
    apply_trade_statistics(trade_pls) if trade_pls.any?
  end

  # Populate win/loss counts, rates, averages, and profit factor on @results
  def apply_trade_statistics(trade_pls)
    Metrics.trade_statistics(trade_pls).each { |metric, value| @results.public_send("#{metric}=", value) }
  end
end
