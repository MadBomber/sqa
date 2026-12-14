# lib/sqa/lab/stats.rb
# frozen_string_literal: true

module SQA
  module Lab
    # Annualized performance statistics from a per-bar return series.
    module Stats
      Summary = Data.define(:sharpe, :sortino, :omega, :max_drawdown, :annual_return,
                            :total_return, :periods_per_year, :bars)

      module_function

      # Bars per year derived from the actual date span, so the annualization
      # is right for daily, weekly or gappy data alike.
      # @param dates [Array<Date>]
      # @return [Float]
      def periods_per_year(dates)
        count = dates.size
        return count.to_f if count < 2

        span_days = (dates.last - dates.first).to_i
        span_days.positive? ? count / (span_days / 365.25) : count.to_f
      end

      # @param returns [Array<Float>] per-bar simple returns
      # @param dates [Array<Date>] one date per return
      # @return [Summary]
      def summarize(returns, dates)
        clean  = sanitize(returns)
        ppy    = periods_per_year(dates)
        curve  = equity(clean)
        ending = curve.last || 1.0

        Summary.new(sharpe: sharpe(clean, ppy), sortino: sortino(clean, ppy), omega: omega(clean),
                    max_drawdown: max_drawdown(curve), annual_return: annualize(ending, clean.size, ppy),
                    total_return: ending - 1.0, periods_per_year: ppy, bars: clean.size)
      end

      # Non-finite returns count as a flat bar.
      def sanitize(returns) = returns.map { |r| r.nil? || !r.to_f.finite? ? 0.0 : r.to_f }

      def mean(values) = values.empty? ? 0.0 : values.sum / values.size

      # Sample standard deviation (n - 1).
      def stddev(values)
        count = values.size
        return 0.0 if count < 2

        avg = mean(values)
        Math.sqrt(values.sum { |v| (v - avg)**2 } / (count - 1))
      end

      # Annualized Sharpe ratio, risk-free rate 0. 0.0 when there is no variance.
      def sharpe(returns, periods_per_year)
        deviation = stddev(returns)
        deviation.positive? ? mean(returns) / deviation * Math.sqrt(periods_per_year) : 0.0
      end

      # Sortino with downside deviation taken as the RMS shortfall below 0 over
      # ALL bars -- not the standard deviation of the losing bars, which shrinks
      # with every flat bar and is 0 when every loss is the same size.
      def sortino(returns, periods_per_year)
        return 0.0 if returns.empty?

        downside = Math.sqrt(returns.sum { |r| [r, 0.0].min**2 } / returns.size)
        downside.positive? ? mean(returns) / downside * Math.sqrt(periods_per_year) : 0.0
      end

      # Sum of gains over sum of losses.
      def omega(returns)
        gains  = returns.select(&:positive?).sum
        losses = -returns.select(&:negative?).sum
        losses.positive? ? gains / losses : Float::INFINITY
      end

      # Compounded equity multiple after each bar (1.0 = starting capital).
      def equity(returns)
        level = 1.0
        returns.map { |r| level *= (1.0 + r) }
      end

      # Worst peak-to-trough decline as a negative fraction (-0.25 = down 25%).
      def max_drawdown(curve)
        peak  = 1.0
        worst = 0.0
        curve.each do |level|
          peak  = level if level > peak
          worst = [worst, (level / peak) - 1.0].min
        end
        worst
      end

      def annualize(ending_equity, bars, periods_per_year)
        return 0.0 unless bars.positive? && ending_equity.positive?

        (ending_equity**(periods_per_year / bars)) - 1.0
      end
    end
  end
end
