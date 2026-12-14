# Trading Strategies

A **strategy** is implemented as a class within the namespace of SQA::Strategy -- see the file lib/sqa/strategy/random.rb as an example.  All strategy classes should have a class method **trade** which is the primary entry point into the strategy.  The class can be extended using the SQA::Strategy::Common module which adds common class methods such as **trade_against** and **desc** (plus small helpers such as **latest** and **prices_with_at_least** for reading values off the vector).  Every built-in strategy extends it except SQA::Strategy::VolumeBreakout and SQA::Strategy::KBS.

## The **trade** Class Method

The method accepts a single parameter called a vector.  The vector parameter is an object that contains the information required by the strategy in order to make a recommendation.  In the examples provided this object is an OpenStruct.  You can either follow this pattern or use your own; however, at this time only one parameter is allowed for the trade method.

## The **trade_against** Class Method

If **trade** is consistently wrong many more times than it is right, don't throw it out.  Just start using the **trade_against** class method instead.  This method takes the recommendation of the **trade** class method and suggests the opposite.

## The **desc** Class Method

You can document your strategy in a markdown formatted file named after the last part of the class name, downcased (SQA::Strategy::Random => random.md).  The **desc** class method looks for that file in the lib/sqa/strategy directory, where common.rb lives.

The **desc** class method prints the markdown file's contents to STDOUT (and returns nil).  When there is no such file it prints "A description of <class name> is not available".  Currently only random.md exists.

## Example Strategies

The following strategies are provided (all are loaded by `require 'sqa'`):

* bollinger_bands.rb - SQA::Strategy::BollingerBands
* consensus.rb - SQA::Strategy::Consensus
* ema.rb - SQA::Strategy::EMA
* kbs_strategy.rb - SQA::Strategy::KBS (RETE rule engine; also usable as an instance via **execute**)
* macd.rb - SQA::Strategy::MACD
* mp.rb - SQA::Strategy::MP
* mr.rb - SQA::Strategy::MR
* random.rb - SQA::Strategy::Random
* rsi.rb - SQA::Strategy::RSI
* sma.rb - SQA::Strategy::SMA
* stochastic.rb - SQA::Strategy::Stochastic
* volume_breakout.rb - SQA::Strategy::VolumeBreakout

## Usage

The SQA::Strategy class manages an Array of trading strategies.  You can add to the Array multiple strategies like this:

```ruby
require 'sqa'
ss = SQA::Strategy.new
ss.add SQA::Strategy::Random.method(:trade)
ss.add SQA::Strategy::SMA.method(:trade)
ss.add SQA::Strategy::EMA
```

Note that if your primary entry point to the trading strategy class is **trade** then the parameter to the **add** function does not have to include the ".method(:entry_point)" -- just use the class name by itself.  If you do not use **trade** as as class method in you strategy class, then the **trade_against** method added by the SQA::Strategy::Common module will not work.

If you want to evaluate the **trade_against** class method in a strategy then you must the "ss.add SQA::Strategy::Random.method(:trade_against)" pattern.

Then for any specific stock create your vector object that contains all the information that the trading strategies need in order to make their recommendations.  Once you have you vector you can then **execute** the Array of strategies.

```ruby
require 'ostruct'

prices = stock.df["adj_close_price"].to_a          # oldest first
vector = OpenStruct.new(prices: prices, rsi: SQAI.rsi(prices, period: 14).last)
result = ss.execute(vector)
#=> [:buy, :sell, :hold]
```

**result** will be an Array of recommendations, one per strategy in the order they were added, on whether to :buy, :sell or :hold.

