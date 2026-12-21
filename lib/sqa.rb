# lib/sqa.rb
# frozen_string_literal: true

# NOTE: The dumbstockapi integration is handled by SQA::Ticker class.
# A separate gem could be created if more extensive API coverage is needed.

#############################################
## Standard Libraries

require 'date'

unless defined?(HOME)
  HOME = Pathname.new(Dir.home)
end

# NOTE: debug_me is optional - loaded if available, otherwise a no-op is defined.
# This keeps it as a development dependency while allowing production use if installed.
if defined?(DebugMe)
  unless respond_to?(:debug_me)
    Object.include(DebugMe)
  end
  $DEBUG_ME = true
else
  begin
    require 'debug_me'
    Object.include(DebugMe)

    $DEBUG_ME = true
  rescue LoadError
    # debug_me is optional - define a no-op if not available
    def debug_me(_tag = nil, &)
      # No-op when debug_me gem is not available
    end
    $DEBUG_ME = false
  end
end

#############################################
## Additional Libraries

begin
  require 'amazing_print'
rescue LoadError
  # amazing_print is optional (development dependency)
end
require 'faraday'
require 'hashie'
require 'lite/statistics'
require 'lite/statistics/monkey_patches' # patch to Enumerable
require 'nenv'
require 'tty-table'

#############################################
## Apply core class monkey patches

# Using these monkey patches to remove need for
# ActiveSupport
require_relative "patches/string"

#############################################
## API wrappers for External Websites

require_relative "api/alpha_vantage_api"

#############################################
## SQA specific code

require_relative "sqa/version"
require_relative "sqa/errors"

require_relative 'sqa/init'

require_relative "sqa/config"
require_relative "sqa/store"
require_relative "sqa/data_frame"
require_relative "sqa/indicator"
require_relative "sqa/fpop"
require_relative "sqa/market_regime"
require_relative "sqa/seasonal_analyzer"
require_relative "sqa/sector_analyzer"
require_relative "sqa/portfolio"
require_relative "sqa/backtest"
require_relative "sqa/strategy"
require_relative "sqa/market_calendar"
require_relative "sqa/stock"
require_relative "sqa/ticker"
require_relative "sqa/stream"
require_relative "sqa/gp"
require_relative "sqa/strategy_generator"
require_relative "sqa/risk_manager"
require_relative "sqa/portfolio_optimizer"
require_relative "sqa/ensemble"
require_relative "sqa/multi_timeframe"
require_relative "sqa/pattern_matcher"
require_relative "sqa/fmp"
require_relative "sqa/finviz"
require_relative "sqa/wall_street_zen"
require_relative "sqa/lab"
require_relative "sqa/screener"
require_relative "sqa/refresh"
require_relative "sqa/correlation"
