# lib/sqa/risk_manager.rb
# frozen_string_literal: true

module SQA
  ##
  # RiskManager - Comprehensive risk management and position sizing
  #
  # Provides methods for:
  # - Value at Risk (VaR): Historical, Parametric, Monte Carlo
  # - Conditional VaR (CVaR / Expected Shortfall)
  # - Position sizing: Kelly Criterion, Fixed Fractional, Percent Volatility
  # - Risk metrics: Sharpe, Sortino, Calmar, Maximum Drawdown
  # - Stop loss calculations
  #
  # @example Basic VaR calculation
  #   returns = stock.df["adj_close_price"].to_a.each_cons(2).map { |a, b| (b - a) / a }
  #   var_95 = SQA::RiskManager.var(returns, confidence: 0.95)
  #   puts "95% VaR: #{(var_95 * 100).round(2)}%"
  #
  # @example Position sizing with Kelly Criterion
  #   position = SQA::RiskManager.kelly_criterion(
  #     win_rate: 0.55,
  #     avg_win: 0.15,
  #     avg_loss: 0.10,
  #     capital: 10_000
  #   )
  #   puts "Optimal position size: $#{position}"
  #
  class RiskManager
    # Sign applied to the ATR offset by .atr_stop_loss: a long stop sits
    # below the price, any other direction (short) above it.
    STOP_SIDES = Hash.new(1).merge(long: -1).freeze

    # Percentiles reported by .monte_carlo_simulation: name => fraction.
    MONTE_CARLO_PERCENTILES = {
      percentile_5: 0.05,
      percentile_25: 0.25,
      percentile_75: 0.75,
      percentile_95: 0.95
    }.freeze

    # Pure statistics behind the risk metrics.
    module Stats
      module_function

      ##
      # Arithmetic mean of a non-empty +values+ array.
      def mean(values)
        values.sum / values.size.to_f
      end

      ##
      # Population variance of a non-empty +values+ array.
      def variance(values)
        mean = mean(values)
        values.map { |v| (v - mean)**2 }.sum / values.size.to_f
      end

      ##
      # Calculate standard deviation
      def standard_deviation(values)
        return 0.0 if values.empty?

        Math.sqrt(variance(values))
      end

      ##
      # Sum of the squares of +values+.
      def sum_of_squares(values)
        values.map { |r| r**2 }.sum
      end

      ##
      # Mean excess return per unit of deviation, annualized; 0.0 when the
      # deviation is zero.
      def annualized_ratio(mean_excess, deviation, periods_per_year)
        return 0.0 if deviation.zero?

        (mean_excess / deviation) * Math.sqrt(periods_per_year)
      end

      ##
      # Downside deviation: squared shortfalls averaged over all periods, or
      # nil when no period fell short.
      def downside_deviation(excess_returns)
        downside_returns = excess_returns.select(&:negative?)
        return nil if downside_returns.empty?

        Math.sqrt(sum_of_squares(downside_returns) / excess_returns.size.to_f)
      end

      ##
      # Kelly formula: f = (p * b - q) / b for win rate p and win/loss ratio b.
      def kelly_fraction(win_rate, win_loss_ratio)
        ((win_rate * win_loss_ratio) - (1.0 - win_rate)) / win_loss_ratio
      end

      ##
      # Compound annual growth rate of a series of period returns.
      def annualized_return(returns, periods_per_year)
        total_return = returns.inject(1.0) { |product, r| product * (1 + r) }
        (total_return**(periods_per_year.to_f / returns.size)) - 1.0
      end

      ##
      # Value path starting at 100.0 that compounds each of +returns+.
      def prices_from_returns(returns)
        returns.inject([100.0]) { |acc, r| acc << (acc.last * (1 + r)) }
      end

      ##
      # For each price, [drawdown from the running peak, running peak index].
      def drawdown_series(prices)
        peak_idx = 0
        prices.each_with_index.map do |price, idx|
          peak_idx = idx if price > prices[peak_idx]
          peak = prices[peak_idx]
          [(price - peak).fdiv(peak), peak_idx]
        end
      end

      ##
      # Index of the first deepest negative drawdown, or nil if none is negative.
      def deepest_drawdown_index(drawdowns)
        drawdowns.each_index.select { |idx| drawdowns[idx].first.negative? }.min_by { |idx| drawdowns[idx].first }
      end

      ##
      # The MONTE_CARLO_PERCENTILES of a sorted array, keyed by name.
      def percentiles(sorted_values)
        size = sorted_values.size
        MONTE_CARLO_PERCENTILES.transform_values { |fraction| sorted_values[(size * fraction).floor] }
      end

      ##
      # A standard normal random draw (Box-Muller transform of two rand calls).
      def standard_normal
        u_1 = rand
        u_2 = rand
        Math.sqrt(-2 * Math.log(u_1)) * Math.cos(2 * Math::PI * u_2)
      end

      ##
      # Historical VaR calculation
      def historical_var(returns, confidence)
        sorted = returns.sort
        index = ((1 - confidence) * sorted.size).floor
        sorted[index]
      end
    end

    class << self
      ##
      # Calculate Value at Risk (VaR) using historical method
      #
      # VaR represents the maximum expected loss over a given time period
      # at a specified confidence level.
      #
      # @param returns [Array<Float>] Array of period returns (e.g., daily returns)
      # @param confidence [Float] Confidence level (default: 0.95 for 95%)
      # @param method [Symbol] Method to use (:historical, :parametric, :monte_carlo)
      # @param simulations [Integer] Number of Monte Carlo simulations (if method is :monte_carlo)
      # @return [Float, nil] Value at Risk as a period return (-0.02 = a 2% loss),
      #   or nil when returns is empty
      #
      # @example
      #   returns = [0.01, -0.02, 0.015, -0.01, 0.005]
      #   var = SQA::RiskManager.var(returns, confidence: 0.95)
      #   # => -0.02 (2% maximum expected loss at 95% confidence)
      #
      def var(returns, confidence: 0.95, method: :historical, simulations: 10_000)
        unless_empty(returns, nil) do
          case method
          when :historical
            Stats.historical_var(returns, confidence)
          when :parametric
            parametric_var(returns, confidence)
          when :monte_carlo
            monte_carlo_var(returns, confidence, simulations)
          else
            raise ArgumentError, "Unknown VaR method: #{method}"
          end
        end
      end

      ##
      # Calculate Conditional Value at Risk (CVaR / Expected Shortfall)
      #
      # CVaR is the expected loss given that the loss exceeds the VaR threshold.
      # It provides a more conservative risk measure than VaR.
      #
      # @param returns [Array<Float>] Array of period returns
      # @param confidence [Float] Confidence level (default: 0.95)
      # @return [Float, nil] CVaR as a period return (mean of the returns at or
      #   below the VaR), or nil when returns is empty
      #
      # @example
      #   returns = [0.01, -0.02, 0.015, -0.03, 0.005]
      #   cvar = SQA::RiskManager.cvar(returns, confidence: 0.75)
      #   # => -0.025 (average of the worst 25% of returns: -0.02 and -0.03)
      #
      def cvar(returns, confidence: 0.95)
        unless_empty(returns, nil) do
          var_threshold = var(returns, confidence: confidence, method: :historical)
          tail_losses = returns.select { |r| r <= var_threshold }

          tail_losses.empty? ? nil : Stats.mean(tail_losses)
        end
      end

      ##
      # Calculate position size using Kelly Criterion
      #
      # Kelly Criterion calculates the optimal fraction of capital to risk
      # based on win rate and win/loss ratio.
      #
      # Formula: f = (p * b - q) / b
      # where:
      #   f = fraction of capital to bet
      #   p = probability of winning
      #   q = probability of losing (1 - p)
      #   b = win/loss ratio (avg_win / avg_loss)
      #
      # @param win_rate [Float] Win rate (0.0 to 1.0)
      # @param avg_win [Float] Average win size (fraction, e.g. 0.10 for 10%)
      # @param avg_loss [Float] Average loss size (fraction, same units as avg_win)
      # @param capital [Float] Total capital available
      # @param max_fraction [Float] Maximum fraction to risk (default: 0.25 for 25%)
      # @return [Float] Dollar amount to allocate (0.0 when the edge is negative)
      #
      # @example
      #   position = SQA::RiskManager.kelly_criterion(
      #     win_rate: 0.60,
      #     avg_win: 0.10,
      #     avg_loss: 0.05,
      #     capital: 10_000,
      #     max_fraction: 0.25
      #   )
      #   # => 2500.0 (Kelly says 0.4, capped at max_fraction)
      #
      def kelly_criterion(win_rate:, avg_win:, avg_loss:, capital:, max_fraction: 0.25)
        return 0.0 if avg_loss.zero? || win_rate >= 1.0 || win_rate <= 0.0

        # Cap at max_fraction (Kelly can be aggressive)
        fraction = [Stats.kelly_fraction(win_rate, avg_win.fdiv(avg_loss)), max_fraction].min
        capital * [fraction, 0.0].max # No negative positions
      end

      ##
      # Calculate position size using Fixed Fractional method
      #
      # Risk a fixed percentage of capital on each trade.
      # Simple and conservative approach.
      #
      # @param capital [Float] Total capital
      # @param risk_fraction [Float] Fraction to risk (e.g., 0.02 for 2%)
      # @return [Float] Dollar amount to risk
      #
      # @example
      #   position = SQA::RiskManager.fixed_fractional(capital: 10_000, risk_fraction: 0.02)
      #   # => 200.0 (risk $200 per trade)
      #
      def fixed_fractional(capital:, risk_fraction: 0.02)
        capital * risk_fraction
      end

      ##
      # Calculate position size using Percent Volatility method
      #
      # Adjust position size based on recent volatility.
      # Higher volatility = smaller position size.
      #
      # @param capital [Float] Total capital
      # @param returns [Array<Float>] Recent returns
      # @param target_volatility [Float] Target portfolio volatility (annualized)
      # @param current_price [Float] Current asset price
      # @return [Integer] Number of shares to buy
      #
      # @example
      #   shares = SQA::RiskManager.percent_volatility(
      #     capital: 10_000,
      #     returns: recent_returns,
      #     target_volatility: 0.15,
      #     current_price: 150.0
      #   )
      #
      def percent_volatility(capital:, returns:, current_price:, target_volatility: 0.15)
        return 0 if returns.empty? || current_price.zero?

        annualized_volatility = annualized_volatility(returns)
        return 0 if annualized_volatility.zero?

        # Calculate position size
        position_value = capital * (target_volatility / annualized_volatility)
        shares = (position_value / current_price).floor

        [shares, 0].max  # No negative shares
      end

      ##
      # Calculate stop loss price based on ATR (Average True Range)
      #
      # @param current_price [Float] Current asset price
      # @param atr [Float] Average True Range
      # @param multiplier [Float] ATR multiplier (default: 2.0)
      # @param direction [Symbol] :long or :short
      # @return [Float] Stop loss price
      #
      # @example
      #   stop = SQA::RiskManager.atr_stop_loss(
      #     current_price: 150.0,
      #     atr: 3.5,
      #     multiplier: 2.0,
      #     direction: :long
      #   )
      #   # => 143.0 (stop at current - 2*ATR)
      #
      def atr_stop_loss(current_price:, atr:, multiplier: 2.0, direction: :long)
        current_price + (STOP_SIDES[direction] * (atr * multiplier))
      end

      ##
      # Calculate maximum drawdown from price series
      #
      # Drawdown is the peak-to-trough decline in portfolio value.
      #
      # @param prices [Array<Float>] Array of prices or portfolio values
      # @return [Hash] { max_drawdown: Float, peak_idx: Integer, trough_idx: Integer,
      #   peak_value: Float, trough_value: Float } (fewer than 2 prices: only the
      #   first three keys, all zero)
      #
      # @example
      #   dd = SQA::RiskManager.max_drawdown([100, 110, 105, 95, 100])
      #   # => { max_drawdown: -0.136, peak_idx: 1, trough_idx: 3, peak_value: 110, trough_value: 95 }
      #
      def max_drawdown(prices)
        return { max_drawdown: 0.0, peak_idx: 0, trough_idx: 0 } if prices.size < 2

        drawdowns = Stats.drawdown_series(prices)
        trough_idx = Stats.deepest_drawdown_index(drawdowns)
        max_dd, peak_idx = trough_idx ? drawdowns[trough_idx] : [0.0, 0]
        trough_idx ||= 0

        {
          max_drawdown: max_dd,
          peak_idx: peak_idx,
          trough_idx: trough_idx,
          peak_value: prices[peak_idx],
          trough_value: prices[trough_idx]
        }
      end

      ##
      # Calculate Sharpe Ratio
      #
      # Measures risk-adjusted return (excess return per unit of risk).
      #
      # @param returns [Array<Float>] Array of period returns
      # @param risk_free_rate [Float] Risk-free rate (annualized, default: 0.02)
      # @param periods_per_year [Integer] Number of periods per year (default: 252 for daily)
      # @return [Float] Sharpe ratio
      #
      # @example
      #   sharpe = SQA::RiskManager.sharpe_ratio(returns, risk_free_rate: 0.02)
      #
      def sharpe_ratio(returns, risk_free_rate: 0.02, periods_per_year: 252)
        unless_empty(returns, 0.0) do
          excess_returns = returns.map { |r| r - (risk_free_rate / periods_per_year) }
          Stats.annualized_ratio(Stats.mean(excess_returns), Stats.standard_deviation(excess_returns), periods_per_year)
        end
      end

      ##
      # Calculate Sortino Ratio
      #
      # Like Sharpe ratio but only penalizes downside volatility.
      #
      # @param returns [Array<Float>] Array of period returns
      # @param target_return [Float] Target return (default: 0.0)
      # @param periods_per_year [Integer] Number of periods per year (default: 252)
      # @return [Float] Sortino ratio
      #
      # @example
      #   sortino = SQA::RiskManager.sortino_ratio(returns)
      #
      def sortino_ratio(returns, target_return: 0.0, periods_per_year: 252)
        unless_empty(returns, 0.0) do
          excess_returns = returns.map { |r| r - target_return }
          deviation = Stats.downside_deviation(excess_returns)

          deviation ? Stats.annualized_ratio(Stats.mean(excess_returns), deviation, periods_per_year) : Float::INFINITY
        end
      end

      ##
      # Calculate Calmar Ratio
      #
      # Ratio of annualized return to maximum drawdown.
      #
      # @param returns [Array<Float>] Array of period returns
      # @param periods_per_year [Integer] Number of periods per year (default: 252)
      # @return [Float] Calmar ratio
      #
      # @example
      #   calmar = SQA::RiskManager.calmar_ratio(returns)
      #
      def calmar_ratio(returns, periods_per_year: 252)
        unless_empty(returns, 0.0) do
          max_dd = max_drawdown(Stats.prices_from_returns(returns))[:max_drawdown].abs

          max_dd.zero? ? 0.0 : Stats.annualized_return(returns, periods_per_year) / max_dd
        end
      end

      ##
      # Monte Carlo simulation for portfolio value
      #
      # @param initial_capital [Float] Starting capital
      # @param returns [Array<Float>] Historical returns to sample from
      # @param periods [Integer] Number of periods to simulate
      # @param simulations [Integer] Number of simulation paths
      # @return [Hash] Simulation results with percentiles
      #
      # @example
      #   results = SQA::RiskManager.monte_carlo_simulation(
      #     initial_capital: 10_000,
      #     returns: historical_returns,
      #     periods: 252,
      #     simulations: 1000
      #   )
      #   puts "95th percentile: $#{results[:percentile_95]}"
      #
      def monte_carlo_simulation(initial_capital:, returns:, periods:, simulations: 1000)
        unless_empty(returns, nil) do
          final_values = simulations.times.map { simulate_one_path(initial_capital, returns, periods) }
          summarize_monte_carlo_results(final_values.sort)
        end
      end

      private

      ##
      # +empty_value+ when +returns+ is empty, otherwise the block's result.
      def unless_empty(returns, empty_value)
        returns.empty? ? empty_value : yield
      end

      ##
      # Standard deviation of +returns+ annualized over 252 trading days.
      def annualized_volatility(returns)
        Stats.standard_deviation(returns) * Math.sqrt(252)
      end

      ##
      # Simulate a single random walk of `periods` steps, compounding a
      # randomly sampled historical return each step, starting from
      # initial_capital.
      def simulate_one_path(initial_capital, returns, periods)
        value = initial_capital
        periods.times do
          random_return = returns.sample
          value *= (1 + random_return)
        end
        value
      end

      ##
      # Build the summary stats hash (mean/median/percentiles/min/max) from
      # a sorted array of simulated final values.
      def summarize_monte_carlo_results(sorted_final_values)
        { mean: Stats.mean(sorted_final_values), median: sorted_final_values[sorted_final_values.size / 2] }
          .merge(Stats.percentiles(sorted_final_values),
                 min: sorted_final_values.first,
                 max: sorted_final_values.last,
                 all_values: sorted_final_values)
      end

      ##
      # Parametric VaR (assumes normal distribution)
      def parametric_var(returns, confidence)
        mean = returns.sum / returns.size.to_f
        std_dev = Stats.standard_deviation(returns)

        # Z-score for confidence level
        z_score = {
          0.90 => -1.28,
          0.95 => -1.645,
          0.99 => -2.33
        }[confidence] || -1.645

        mean + (z_score * std_dev)
      end

      ##
      # Monte Carlo VaR
      def monte_carlo_var(returns, confidence, simulations)
        mean = Stats.mean(returns)
        std_dev = Stats.standard_deviation(returns)

        # Generate random returns
        simulated = Array.new(simulations) { mean + (std_dev * Stats.standard_normal) }

        Stats.historical_var(simulated, confidence)
      end
    end
  end
end
