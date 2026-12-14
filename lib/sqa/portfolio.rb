# lib/sqa/portfolio.rb
# frozen_string_literal: true

require 'date'
require 'csv'

class SQA::Portfolio
  attr_accessor :positions, :trades, :cash, :initial_cash, :commission

  # Represents a single position in the portfolio
  Position = Struct.new(:ticker, :shares, :avg_cost, :total_cost) do
    def value(current_price)
      shares * current_price
    end

    def profit_loss(current_price)
      (current_price - avg_cost) * shares
    end

    def profit_loss_percent(current_price)
      return 0.0 if avg_cost.zero?
      (current_price - avg_cost).fdiv(avg_cost) * 100.0
    end

    # Add +added_shares+ bought for +cost+ in total, re-averaging the cost.
    def add(added_shares, cost)
      self.shares += added_shares
      self.total_cost += cost
      self.avg_cost = total_cost.fdiv(shares)
    end

    # Remove +sold_shares+, reducing the total cost proportionally;
    # avg_cost stays the same.
    def remove(sold_shares)
      cost_per_share = total_cost.fdiv(shares)
      self.shares -= sold_shares
      self.total_cost -= (cost_per_share * sold_shares)
    end
  end

  # Represents a single trade
  Trade = Struct.new(:ticker, :action, :shares, :price, :date, :total, :commission) do
    def to_h
      {
        ticker: ticker,
        action: action,
        shares: shares,
        price: price,
        date: date,
        total: total,
        commission: commission
      }
    end

    # The position after this buy: +position+ with the shares added, or a
    # new position when there is none yet.
    def bought_into(position)
      return Position.new(ticker, shares, price, total) unless position

      position.add(shares, total)
      position
    end
  end

  # Columns of the positions CSV (#save_to_csv / .load_from_csv)
  POSITION_COLUMNS = %w[ticker shares avg_cost total_cost].freeze

  # Columns of the trade history CSV (#save_trades_to_csv)
  TRADE_COLUMNS = %i[date ticker action shares price total commission].freeze

  def initialize(initial_cash: 10_000.0, commission: 0.0)
    @initial_cash = initial_cash
    @cash = initial_cash
    @commission = commission  # Commission per trade (flat fee or percentage)
    @positions = {}  # { ticker => Position }
    @trades = []     # Array of Trade objects
  end

  # Buy shares of a stock
  # @param ticker [String] Stock ticker symbol
  # @param shares [Integer] Number of shares to buy
  # @param price [Float] Price per share
  # @param date [Date] Date of trade
  # @return [Trade] The executed trade
  #
  # @example Buy 10 shares of AAPL
  #   portfolio = SQA::Portfolio.new(initial_cash: 10_000, commission: 1.0)
  #   trade = portfolio.buy('AAPL', shares: 10, price: 150.0)
  #   trade.action  # => :buy
  #   trade.total   # => 1500.0
  #   portfolio.cash  # => 8499.0 (10_000 - 1500 - 1.0 commission)
  #
  # @example Buy multiple stocks
  #   portfolio.buy('AAPL', shares: 10, price: 150.0)
  #   portfolio.buy('MSFT', shares: 5, price: 300.0)
  #   portfolio.positions.size  # => 2
  #
  def buy(ticker, shares:, price:, date: Date.today)
    validate_trade!(shares, price)

    total_cost = shares * price
    commission = calculate_commission(total_cost)
    debit_cash!(total_cost + commission)

    trade = Trade.new(ticker, :buy, shares, price, date, total_cost, commission)
    @positions[ticker] = trade.bought_into(@positions[ticker])
    @trades.push(trade).last
  end

  # Sell shares of a stock
  # @param ticker [String] Stock ticker symbol
  # @param shares [Integer] Number of shares to sell
  # @param price [Float] Price per share
  # @param date [Date] Date of trade
  # @return [Trade] The executed trade
  #
  # @example Sell entire position for profit
  #   portfolio = SQA::Portfolio.new(initial_cash: 10_000, commission: 1.0)
  #   portfolio.buy('AAPL', shares: 10, price: 150.0)
  #   trade = portfolio.sell('AAPL', shares: 10, price: 160.0)
  #   trade.total  # => 1600.0
  #   portfolio.cash  # => 10098.0 (8499.0 after the buy + 1600.0 - 1.0 commission)
  #
  # @example Partial sale
  #   portfolio.buy('AAPL', shares: 100, price: 150.0)
  #   portfolio.sell('AAPL', shares: 50, price: 160.0)  # Sell half
  #   portfolio.position('AAPL').shares  # => 50
  #
  def sell(ticker, shares:, price:, date: Date.today)
    validate_trade!(shares, price)
    check_holding!(ticker, shares)

    total_sale = shares * price
    commission = calculate_commission(total_sale)

    close_or_reduce(ticker, shares)
    @cash += total_sale - commission
    @trades.push(Trade.new(ticker, :sell, shares, price, date, total_sale, commission)).last
  end

  # Get current position for a ticker
  # @param ticker [String] Stock ticker symbol
  # @return [Position, nil] The position or nil if not found
  def position(ticker)
    @positions[ticker]
  end

  # Get all current positions
  # @return [Hash] Hash of ticker => Position
  def all_positions
    @positions
  end

  # Calculate total portfolio value
  # @param current_prices [Hash] Hash of ticker => current_price
  # @return [Float] Total portfolio value (cash + positions)
  #
  # @example Calculate portfolio value with current prices
  #   portfolio = SQA::Portfolio.new(initial_cash: 10_000)
  #   portfolio.buy('AAPL', shares: 10, price: 150.0)
  #   portfolio.buy('MSFT', shares: 5, price: 300.0)
  #
  #   current_prices = { 'AAPL' => 160.0, 'MSFT' => 310.0 }
  #   portfolio.value(current_prices)  # => 10_000 - 1500 - 1500 + 1600 + 1550 = 10_150
  #
  # @example Without current prices (uses avg_cost)
  #   portfolio.value  # Uses purchase prices if no current prices provided
  #
  def value(current_prices = {})
    positions_value = @positions.sum do |ticker, pos|
      current_price = current_prices[ticker] || pos.avg_cost
      pos.value(current_price)
    end

    @cash + positions_value
  end

  # Calculate total profit/loss across all positions
  # @param current_prices [Hash] Hash of ticker => current_price
  # @return [Float] Total P&L
  def profit_loss(current_prices = {})
    value(current_prices) - @initial_cash
  end

  # Calculate profit/loss percentage
  # @param current_prices [Hash] Hash of ticker => current_price
  # @return [Float] P&L percentage
  def profit_loss_percent(current_prices = {})
    return 0.0 if @initial_cash.zero?
    profit_loss(current_prices).fdiv(@initial_cash) * 100.0
  end

  # Calculate total return (including dividends if tracked)
  # @param current_prices [Hash] Hash of ticker => current_price
  # @return [Float] Total return as decimal (e.g., 0.15 for 15%)
  def total_return(current_prices = {})
    return 0.0 if @initial_cash.zero?
    profit_loss(current_prices).fdiv(@initial_cash)
  end

  # Get trade history
  # @return [Array<Trade>] Array of all trades
  def trade_history
    @trades
  end

  # Get summary statistics
  # @param current_prices [Hash] Hash of ticker => current_price
  # @return [Hash] Summary statistics
  #
  # @example Get portfolio performance summary
  #   portfolio = SQA::Portfolio.new(initial_cash: 10_000, commission: 1.0)
  #   portfolio.buy('AAPL', shares: 10, price: 150.0)
  #   portfolio.sell('AAPL', shares: 5, price: 160.0)
  #
  #   summary = portfolio.summary({ 'AAPL' => 165.0 })
  #   summary[:initial_cash]        # => 10_000
  #   summary[:current_cash]        # => 9298.0
  #   summary[:positions_count]     # => 1
  #   summary[:total_value]         # => 10123.0
  #   summary[:profit_loss_percent] # => 1.23
  #   summary[:total_trades]        # => 2
  #   summary[:buy_trades]          # => 1
  #   summary[:sell_trades]         # => 1
  #
  def summary(current_prices = {})
    {
      initial_cash: @initial_cash,
      current_cash: @cash,
      positions_count: @positions.size,
      total_value: value(current_prices),
      profit_loss: profit_loss(current_prices),
      profit_loss_percent: profit_loss_percent(current_prices),
      total_return: total_return(current_prices),
      total_trades: @trades.size,
      buy_trades: @trades.count { |t| t.action == :buy },
      sell_trades: @trades.count { |t| t.action == :sell }
    }
  end

  # Save portfolio to CSV file
  # @param filename [String] Path to CSV file
  def save_to_csv(filename)
    rows = @positions.map { |ticker, pos| [ticker, *pos.to_h.values_at(:shares, :avg_cost, :total_cost)] }
    File.binwrite(filename, CSV.generate_lines([POSITION_COLUMNS, *rows]))
  end

  # Save trade history to CSV file
  # @param filename [String] Path to CSV file
  def save_trades_to_csv(filename)
    rows = @trades.map { |trade| trade.to_h.values_at(*TRADE_COLUMNS) }
    File.binwrite(filename, CSV.generate_lines([TRADE_COLUMNS.map(&:to_s), *rows]))
  end

  # Load portfolio from CSV file
  # @param filename [String] Path to CSV file
  def self.load_from_csv(filename)
    portfolio = new(initial_cash: 0)

    CSV.foreach(filename, headers: true) do |row|
      ticker = row['ticker']
      shares = row['shares'].to_i
      avg_cost = row['avg_cost'].to_f
      total_cost = row['total_cost'].to_f

      portfolio.positions[ticker] = Position.new(
        ticker,
        shares,
        avg_cost,
        total_cost
      )
    end

    portfolio
  end

  private

  # Calculate commission for a trade
  # @param _total [Float] Total trade value (unused by the flat model, kept so
  #   value-based commission models can share the signature)
  # @return [Float] Commission amount
  def calculate_commission(_total)
    # Simple flat commission model
    @commission
  end

  # @raise [BadParameterError] unless shares and price are both positive
  def validate_trade!(shares, price)
    raise BadParameterError, "Shares must be positive" if shares <= 0
    raise BadParameterError, "Price must be positive" if price <= 0
  end

  # Deduct +amount+ from cash.
  # @raise [RuntimeError] if cash is short of +amount+ (cash is unchanged)
  def debit_cash!(amount)
    raise "Insufficient funds: need #{amount}, have #{@cash}" if amount > @cash

    @cash -= amount
  end

  # Checks that a position in +ticker+ holds at least +shares+.
  # @raise [RuntimeError] if there is no position or too few shares
  def check_holding!(ticker, shares)
    held = @positions[ticker]&.shares
    raise "No position in #{ticker}" unless held
    raise "Insufficient shares: trying to sell #{shares}, have #{held}" if shares > held
  end

  # Remove +shares+ from the position in +ticker+, closing it when all are sold.
  def close_or_reduce(ticker, shares)
    pos = @positions[ticker]
    return @positions.delete(ticker) if shares == pos.shares

    pos.remove(shares)
  end
end
