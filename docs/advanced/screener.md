# Stock Screener

`SQA::Screener` answers one question: which tickers in the market store match
these conditions on their latest bar?

A condition is an SQLite expression. Its columns are prices and
[TA-Lib](https://ta-lib.org) indicators, written by name. The screener reads
the names in the condition, computes those values for every ticker, and runs
the condition over the resulting rows, one row per ticker.

```ruby
require 'sqa'
SQA.init

SQA::Screener.run('rsi_14 < 30 AND close > sma_200', order: 'rsi_14')
# => [{"ticker" => "...", "timestamp" => "2026-12-18", "close" => ..., "rsi_14" => ..., "sma_200" => ...}, ...]
```

!!! warning "Educational tool"
    A screen finds tickers whose numbers match a condition. It is not advice
    and says nothing about what a stock will do next.

## Examples

```ruby
# Golden cross on the latest bar
SQA::Screener.run('sma_50_prev < sma_200_prev AND sma_50 > sma_200')

# Volume at least twice its 20-day average
SQA::Screener.run('volume > 2 * sma_20_volume', order: 'volume / sma_20_volume DESC')

# Top ten gainers and losers on the day
SQA::Screener.run(order: 'roc_1 DESC', limit: 10)
SQA::Screener.run(order: 'roc_1', limit: 10)

# Within 2% of the 52-week high
SQA::Screener.run('close >= 0.98 * max_252_high')

# Closed below the lower Bollinger Band
SQA::Screener.run('close < bbands_20_2_2_lower')

# A bullish engulfing candle today
SQA::Screener.run('cdlengulfing > 0')

# Show more columns than the condition uses
SQA::Screener.run('rsi_14 > 70', columns: 'macd_hist atr_14 adx_14')
```

SQLite's functions and operators work as usual: `abs(close - sma_20) / sma_20 < 0.01`,
`ticker IN ('aapl', 'msft')`, `rsi_14 BETWEEN 40 AND 60`. A name followed by
`(` is an SQL function, so `max(open, close)` is SQLite's `MAX`, while a bare
`max_252` is TA-Lib's.

## Column names

Prices: `open`, `high`, `low`, `close`, `adj_close`, `volume`. Every row also
has `ticker` and `timestamp` (the date of its latest bar).

Indicators are TA-Lib function names, lowercase, with their parts joined by
underscores:

```
<function>[_<option>...][_<output>][_<series>][_prev[N]]
```

| Part | Meaning | Examples |
|------|---------|----------|
| function | Any TA-Lib function (`SMA`, `RSI`, `MACD`, `PLUS_DI`, `CDLDOJI`, ...) | `rsi`, `plus_di`, `cdldoji` |
| option | Option values in TA-Lib's order for that function. Those left out keep TA-Lib's defaults. Write a decimal point as `p`. | `sma_20`, `macd_12_26_9`, `sar_0p02_0p2` |
| output | One output of a function that has several. The first output when left out. The name may drop the function's prefix or a `_band` suffix. | `macd_hist`, `macd_signal`, `bbands_upper`, `stoch_slow_d` |
| series | The price a single-series function reads. `close` when left out. Functions that read OHLC prices themselves (ATR, ADX, STOCH, candles) take no series. | `sma_20_volume`, `max_252_high` |
| prev | The value one bar back, or N bars back. Prices take it too. | `sma_50_prev`, `close_prev5` |

To see a function's options in order, with defaults, and its outputs:

```ruby
info = SQA::TAI::Native.function_info('BBANDS')
info.opt_inputs.map { [it.name, it.default_value] }
# => [["optInTimePeriod", 20.0], ["optInNbDevUp", 2.0], ["optInNbDevDn", 2.0], ["optInMAType", 0.0]]
info.outputs.map(&:name)
# => ["outRealUpperBand", "outRealMiddleBand", "outRealLowerBand"]
```

A name the screener cannot resolve raises `ArgumentError` before anything is
computed. Functions that compare two series (`BETA`, `CORREL`) cannot be
screened on.

## Options

| Keyword | Default | Meaning |
|---------|---------|---------|
| `order:` | none | SQLite `ORDER BY` expression (`rsi_14`, `roc_1 DESC`) |
| `limit:` | none | The most rows to return |
| `columns:` | `[]` | More columns to show (`"rsi_14 sma_50"` or an Array) |
| `tickers:` | every ticker in the store | The tickers to screen |
| `as_of:` | the newest bar | Screen as of an earlier date |
| `bars:` | 500 | How many of each ticker's newest bars to read |
| `stale:` | `:skip` | `:skip` leaves out tickers whose latest bar is older than the newest one screened; `:keep` screens them on their own latest bar |
| `store:` | `SQA::Store.market` | The market store to read |

`bars:` sets how much history each indicator sees. An indicator that needs
more bars than that comes back as `nil` (SQL `NULL`), and a comparison with
`NULL` matches nothing. Exponential averages (EMA, RSI, MACD) take a few times
their period to settle, so 500 bars covers a 200-day EMA with room to spare.

## Saved screens

Screens used again and again can be kept by name in a YAML file,
`screens.yml` in SQA's config directory: `$XDG_CONFIG_HOME/sqa/screens.yml`
when `XDG_CONFIG_HOME` is set, otherwise `~/.config/sqa/screens.yml` (beside
`sqa.yml`). To keep it somewhere else, set the `SQA_SCREENS_FILE`
environment variable, or `screens_file:` in `sqa.yml` (a leading `~` is
expanded):

```bash
export SQA_SCREENS_FILE=~/trading/screens.yml
```

Each top-level key names a screen. Its value holds a
`description` and any of the screener's keywords: `where`, `order`, `limit`,
`columns`.

```yaml
golden_cross:
  description: 50-day SMA crossed above the 200-day SMA today
  where: sma_50_prev <= sma_200_prev AND sma_50 > sma_200

top_gainers:
  description: Biggest one-day percentage gains
  order: roc_1 DESC
  limit: 10
  columns: volume
```

`SQA::Screener.named` returns a screener for one of them, ready to run.
Keywords given to it replace the saved ones or choose the universe:

```ruby
SQA::Screener.named(:golden_cross).run
SQA::Screener.named(:top_gainers, limit: 5, as_of: '2026-12-01').run
SQA::Screener.named(:oversold, path: 'my_screens.yml').run
```

`SQA::Screener::Library` reads the whole file: `#names` lists the screens in
file order, and `#fetch(name)` returns a `Screen` with its `description`.

```ruby
library = SQA::Screener::Library.new
library.names                          # => ["top_gainers", "top_losers", ...]
library.fetch(:golden_cross).description
```

A missing file, a file that is not valid YAML, a screen that is not a
mapping, or a key other than those five raises `ArgumentError`.
An unknown name raises `KeyError`, listing the names
the file has.

### Saving a screen

`SQA::Screener#save` adds a screener to the screens file under a name, so
`named` can run it again. It saves the condition, order, limit and the
columns asked for with `columns:`; the universe (`tickers:`, `as_of:`, ...)
is not part of a screen.

```ruby
SQA::Screener.new('rsi_14 < 35 AND close > sma_50', order: 'rsi_14', limit: 10, columns: 'macd_hist')
             .save(:dip_in_uptrend, description: 'RSI under 35 above the 50-day SMA')

SQA::Screener.named(:dip_in_uptrend).run
```

The screen is written to SQA's configured screens file (`path:` picks
another) as YAML text added at the end of the file, so its comments, layout
and other screens are kept as they are:

```yaml
dip_in_uptrend:
  description: RSI under 35 above the 50-day SMA
  where: rsi_14 < 35 AND close > sma_50
  order: rsi_14
  limit: 10
  columns: macd_hist
```

A name already in the file is refused unless `replace: true` is given; then
only that screen's lines (its name and the indented lines under it) are
swapped for the new ones. A name is letters, digits, `_` and `-`. A missing
file, and its directory, are created. The new text is checked by loading it
as a screens file before it replaces the old one, so a failed save leaves the
file as it was. `#to_screen(name, description:)` returns the `Screen` that
`save` would write.

## How it works

1. Every bare name in `where:`, `order:` and `columns:` is parsed into a
   column: a price, or a TA-Lib call with its options, output, series and
   bar offset.
2. For each ticker, the newest `bars:` prices are read from the market store,
   oldest first. Each distinct TA-Lib call runs once per ticker (`macd_hist`
   and `macd_signal_prev` share a single MACD run), and each column takes its
   value from the latest bar or the one it names.
3. The rows go into a private in-memory SQLite table named `screen`, and
   `SELECT * FROM screen WHERE (...) ORDER BY ... LIMIT ...` runs over it.
   `SQA::Screener#sql` shows that statement. The market store is only read,
   never written.

A screen over about 300 tickers takes a fraction of a second.
