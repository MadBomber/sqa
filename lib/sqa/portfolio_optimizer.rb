# lib/sqa/portfolio_optimizer.rb
# frozen_string_literal: true

module SQA
  ##
  # PortfolioOptimizer - Multi-objective portfolio optimization
  #
  # Provides methods for:
  # - Mean-Variance Optimization (Markowitz)
  # - Multi-objective optimization (return vs risk vs drawdown)
  # - Efficient Frontier calculation
  # - Risk Parity allocation
  # - Minimum Variance portfolio
  # - Maximum Sharpe portfolio
  #
  # @example Find optimal portfolio weights
  #   returns_matrix = [
  #     [0.01, -0.02, 0.015],  # Stock 1 returns
  #     [0.02, 0.01, -0.01],   # Stock 2 returns
  #     [-0.01, 0.03, 0.02]    # Stock 3 returns
  #   ]
  #   result = SQA::PortfolioOptimizer.maximum_sharpe(returns_matrix)
  #   result[:weights]  # => [0.3, 0.37, 0.33] (random search; varies run to run)
  #
  class PortfolioOptimizer
    # Pure portfolio arithmetic behind the optimizers.
    module Calc
      module_function

      ##
      # Portfolio return in one period: each asset's return times its weight
      def period_return(returns_matrix, weights, period_idx)
        returns_matrix.each_with_index.sum { |asset_returns, asset_idx| asset_returns[period_idx] * weights[asset_idx] }
      end

      ##
      # +variance+ plus one row of w^T * Σ * w, accumulated in order
      def add_row_variance(variance, weight_row, weights, covariance_row)
        weights.each_with_index.inject(variance) do |sum, (weight_col, col)|
          sum + (weight_row * weight_col * covariance_row[col])
        end
      end

      ##
      # Arithmetic mean of +values+
      def mean(values)
        values.sum / values.size.to_f
      end

      ##
      # Population standard deviation of one asset's returns
      def volatility(asset_returns)
        mean = mean(asset_returns)
        Math.sqrt(asset_returns.map { |r| (r - mean)**2 }.sum / asset_returns.size.to_f)
      end

      ##
      # Action, share count and signed value of trading +shares+ (negative
      # to sell) at +price+.
      def share_order(shares, price)
        { action: shares.positive? ? :buy : :sell, shares: shares.abs, value: shares * price }
      end

      ##
      # One objective's contribution: the metric times its weight, scaled up
      # by 10; 0.0 for an objective that was not requested.
      def objective_term(value, weight)
        weight ? value * weight * 10 : 0.0
      end

      ##
      # Annualized mean return and volatility of a portfolio
      def annualized(port_returns, variance)
        {
          return: (port_returns.sum / port_returns.size.to_f) * 252,
          volatility: Math.sqrt(variance) * Math.sqrt(252)
        }
      end

      ##
      # Scale weights so they sum to 1.0
      def normalize_weights(weights)
        sum = weights.sum
        weights.map { |weight| weight / sum }
      end

      ##
      # The first +num_periods+ returns, each less +mean+
      def deviations(returns, mean, num_periods)
        returns.first(num_periods).map { |r| r - mean }
      end

      ##
      # One row of the covariance matrix: +row_deviations+ against each
      # asset's deviations
      def covariance_row(row_deviations, deviations, num_periods)
        deviations.map { |col_deviations| covariance(row_deviations, col_deviations, num_periods) }
      end

      ##
      # Sample covariance of two assets from their deviations over num_periods
      def covariance(deviations_a, deviations_b, num_periods)
        deviations_a.zip(deviations_b).inject(0.0) { |cov, (dev_a, dev_b)| cov + (dev_a * dev_b) } / (num_periods - 1).to_f
      end

      ##
      # Is a rebalancing move of +difference+ dollars too small (under $1), or
      # impossible for lack of a +price+?
      def negligible_trade?(difference, price)
        difference.abs < 1.0 || price.nil? || price.zero?
      end
    end

    class << self
      ##
      # Calculate portfolio returns given weights
      #
      # @param returns_matrix [Array<Array<Float>>] Returns for each asset (rows = assets, cols = periods)
      # @param weights [Array<Float>] Portfolio weights (must sum to 1.0)
      # @return [Array<Float>] Portfolio returns over time
      #
      def portfolio_returns(returns_matrix, weights)
        num_periods = returns_matrix.first.size

        num_periods.times.map { |period_idx| Calc.period_return(returns_matrix, weights, period_idx) }
      end

      ##
      # Calculate portfolio variance
      #
      # @param returns_matrix [Array<Array<Float>>] Returns for each asset
      # @param weights [Array<Float>] Portfolio weights
      # @return [Float] Portfolio variance
      #
      def portfolio_variance(returns_matrix, weights)
        covariance_matrix = calculate_covariance_matrix(returns_matrix)

        # Portfolio variance = w^T * Σ * w
        weights.each_with_index.inject(0.0) do |variance, (weight_row, row)|
          Calc.add_row_variance(variance, weight_row, weights, covariance_matrix[row])
        end
      end

      ##
      # Find Maximum Sharpe Ratio portfolio
      #
      # Uses numerical optimization to find weights that maximize Sharpe ratio.
      #
      # @param returns_matrix [Array<Array<Float>>] Returns for each asset
      # @param risk_free_rate [Float] Risk-free rate (default: 0.02)
      # @param constraints [Hash] Optimization constraints
      # @return [Hash] { weights: Array, sharpe: Float, return: Float, volatility: Float }
      #
      def maximum_sharpe(returns_matrix, risk_free_rate: 0.02, constraints: {})
        num_assets = returns_matrix.size

        # Random search optimization (simple but effective)
        best_weights, best_sharpe = search_best do
          weights = random_weights(num_assets, constraints)
          [weights, SQA::RiskManager.sharpe_ratio(portfolio_returns(returns_matrix, weights), risk_free_rate: risk_free_rate)]
        end

        { weights: best_weights, sharpe: best_sharpe }
          .merge(Calc.annualized(portfolio_returns(returns_matrix, best_weights),
                                 portfolio_variance(returns_matrix, best_weights)))
      end

      ##
      # Find Minimum Variance portfolio
      #
      # @param returns_matrix [Array<Array<Float>>] Returns for each asset
      # @param constraints [Hash] Optimization constraints
      # @return [Hash] { weights: Array, variance: Float, volatility: Float }
      #
      def minimum_variance(returns_matrix, constraints: {})
        num_assets = returns_matrix.size

        # Random search, maximizing the negated variance
        best_weights, best_score = search_best do
          weights = random_weights(num_assets, constraints)
          [weights, -portfolio_variance(returns_matrix, weights)]
        end
        best_variance = -best_score

        {
          weights: best_weights,
          variance: best_variance,
          volatility: Math.sqrt(best_variance) * Math.sqrt(252)  # Annualized
        }
      end

      ##
      # Calculate Risk Parity portfolio
      #
      # Allocate weights so each asset contributes equally to portfolio risk.
      #
      # @param returns_matrix [Array<Array<Float>>] Returns for each asset
      # @return [Hash] { weights: Array, volatility: Float }
      #
      def risk_parity(returns_matrix)
        # Inverse volatility weighting (approximation of risk parity)
        weights = Calc.normalize_weights(returns_matrix.map { |asset_returns| 1.0 / Calc.volatility(asset_returns) })

        {
          weights: weights,
          volatility: Math.sqrt(portfolio_variance(returns_matrix, weights)) * Math.sqrt(252)
        }
      end

      ##
      # Calculate Efficient Frontier
      #
      # Generate portfolios along the efficient frontier.
      #
      # @param returns_matrix [Array<Array<Float>>] Returns for each asset
      # @param num_portfolios [Integer] Number of portfolios to generate
      # @return [Array<Hash>] Array of portfolio hashes
      #
      def efficient_frontier(returns_matrix, num_portfolios: 50)
        portfolios = Array.new(num_portfolios) { frontier_portfolio(returns_matrix) }

        # Sort by volatility
        portfolios.sort_by { |p| p[:volatility] }
      end

      ##
      # Multi-objective optimization
      #
      # Optimize portfolio for multiple objectives simultaneously.
      #
      # @param returns_matrix [Array<Array<Float>>] Returns for each asset
      # @param objectives [Hash] Objectives with weights
      # @return [Hash] Optimal portfolio
      #
      # @example
      #   result = SQA::PortfolioOptimizer.multi_objective(
      #     returns_matrix,
      #     objectives: {
      #       maximize_return: 0.4,
      #       minimize_volatility: 0.3,
      #       minimize_drawdown: 0.3
      #     }
      #   )
      #
      def multi_objective(returns_matrix, objectives: {})
        num_assets = returns_matrix.size
        objectives = normalize_multi_objective_weights(objectives)

        best_portfolio, = search_best do
          candidate = evaluate_multi_objective_candidate(returns_matrix, random_weights(num_assets, {}), objectives)
          [candidate, candidate[:composite_score]]
        end

        best_portfolio
      end

      ##
      # Equal weight portfolio (1/N rule)
      #
      # @param num_assets [Integer] Number of assets
      # @return [Array<Float>] Equal weights
      #
      def equal_weight(num_assets)
        weight = 1.0 / num_assets
        Array.new(num_assets, weight)
      end

      ##
      # Rebalance portfolio to target weights
      #
      # @param current_values [Hash] Current holdings { ticker => value }
      # @param target_weights [Hash] Target weights { ticker => weight }
      # @param total_value [Float] Total portfolio value
      # @param prices [Hash] Current prices { ticker => price }
      # @return [Hash] Rebalancing trades { ticker => { action: :buy/:sell, shares: N, value: $ } }
      #
      def rebalance(current_values:, target_weights:, total_value:, prices:)
        target_weights.filter_map do |ticker, target_weight|
          trade = rebalance_trade(current_values[ticker] || 0.0, target_weight, total_value, prices[ticker])
          [ticker, trade] if trade
        end.to_h
      end

      private

      ##
      # Run the block 10,000 times; each run returns [candidate, score].
      # @return [Array] the first candidate with the highest score and that
      #   score ([nil, -Infinity] when no score beats -Infinity)
      def search_best(trials = 10_000)
        best = [nil, -Float::INFINITY]
        trials.times do
          candidate = yield
          best = candidate if candidate.last > best.last
        end
        best
      end

      ##
      # One random portfolio on the efficient frontier
      def frontier_portfolio(returns_matrix)
        weights = random_weights(returns_matrix.size, {})
        port_returns = portfolio_returns(returns_matrix, weights)

        { weights: weights }
          .merge(Calc.annualized(port_returns, portfolio_variance(returns_matrix, weights)),
                 sharpe: SQA::RiskManager.sharpe_ratio(port_returns))
      end

      ##
      # Absolute maximum drawdown of a value path compounding +port_returns+ from 100
      def max_drawdown_of(port_returns)
        prices = port_returns.inject([100.0]) { |acc, r| acc << (acc.last * (1 + r)) }
        SQA::RiskManager.max_drawdown(prices)[:max_drawdown].abs
      end

      ##
      # The trade moving one holding from +current_value+ to +target_weight+
      # of +total_value+, or nil when the move is under $1 or there is no price.
      def rebalance_trade(current_value, target_weight, total_value, price)
        difference = (total_value * target_weight) - current_value
        return nil if Calc.negligible_trade?(difference, price)

        Calc.share_order((difference / price).round, price)
            .merge(current_weight: current_value.fdiv(total_value), target_weight: target_weight)
      end

      ##
      # Fill in default objectives (if none given) and normalize their
      # weights so they sum to 1.0.
      def normalize_multi_objective_weights(objectives)
        if objectives.empty?
          objectives = {
            maximize_return: 0.33,
            minimize_volatility: 0.33,
            minimize_drawdown: 0.34
          }
        end

        total_weight = objectives.values.sum
        objectives.transform_values { |v| v / total_weight }
      end

      ##
      # Evaluate one candidate weight set against the multi-objective
      # scoring function, returning the full portfolio result hash.
      def evaluate_multi_objective_candidate(returns_matrix, weights, objectives)
        port_returns = portfolio_returns(returns_matrix, weights)
        variance = portfolio_variance(returns_matrix, weights)
        max_dd = max_drawdown_of(port_returns)

        { weights: weights }.merge(
          Calc.annualized(port_returns, variance),
          max_drawdown: max_dd,
          sharpe: SQA::RiskManager.sharpe_ratio(port_returns),
          composite_score: multi_objective_score(objectives, Calc.mean(port_returns), Math.sqrt(variance), max_dd)
        )
      end

      ##
      # Composite score combining return, volatility, and drawdown objectives
      def multi_objective_score(objectives, mean_return, volatility, max_dd)
        metrics = {
          maximize_return: mean_return * 252,
          minimize_volatility: -(volatility * Math.sqrt(252)),
          minimize_drawdown: -max_dd
        }

        # Summed in order (not Array#sum's compensated sum) so the score is reproducible
        metrics.inject(0.0) { |score, (objective, value)| score + Calc.objective_term(value, objectives[objective]) }
      end

      ##
      # Calculate covariance matrix
      def calculate_covariance_matrix(returns_matrix)
        num_periods = returns_matrix.first.size
        deviations = returns_matrix.map { |returns| Calc.deviations(returns, Calc.mean(returns), num_periods) }

        deviations.map { |row_deviations| Calc.covariance_row(row_deviations, deviations, num_periods) }
      end

      ##
      # Generate random portfolio weights
      def random_weights(num_assets, constraints)
        # Generate random weights that sum to 1.0
        weights = Calc.normalize_weights(num_assets.times.map { rand })

        # Apply constraints
        min_weight = constraints[:min_weight] || 0.0
        max_weight = constraints[:max_weight] || 1.0

        # Adjust if constraints violated, then renormalize
        Calc.normalize_weights(weights.map { |weight| weight.clamp(min_weight, max_weight) })
      end
    end
  end
end
