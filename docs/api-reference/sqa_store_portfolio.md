# 📦 SQA::Store::Portfolio

!!! note "Description"
    Persistent store for portfolios, their trades, positions, and valuation
    history. Backed by `portfolio.db`.
    
    Unlike {SQA::Store::Market}, nothing in here can be re-fetched from an
    API — it is the user's own record. That asymmetry is the whole reason the
    two databases are separate files: `sqa.db` can be deleted to force a
    refresh without putting trade history at risk.
    
    Not to be confused with {SQA::Portfolio}, the in-memory portfolio object
    that {SQA::Backtest} drives. This class persists that object; it does not
    replace it. Backtests and genetic-programming runs create thousands of
    throwaway portfolios and must never touch the disk, so persistence is
    always an explicit call.
    
    The class body holds portfolios, trades, positions and valuations; the
    {Editing} and {Transfer} modules (included below) hold editing, and
    copying / saving / loading / import / export.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:38`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L38)
    
    **Inherits from:** `SQA::Store::Base`

## 🏭 Class Methods

### `.increase(fill, held)`

Applies a buy or an open to a holding.

Pure: no database, no instance state. A first purchase establishes
the basis; a subsequent one averages into it.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fill` | `Fill` |  |
    | `held` | `Holding, nil` | Existing holding, if any |
!!! success "Returns"

    **Type:** `Holding`

    

    The resulting holding

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:171`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L171)

---

### `.decrease(fill, held)`

Applies a sale to a holding.

Pure, as {.increase} is.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `fill` | `Fill` |  |
    | `held` | `Holding, nil` |  |
!!! success "Returns"

    **Type:** `Holding, nil`

    

    nil when the sale closes the position entirely

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:181`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L181)

---

### `.iso_date(value)`

Normalizes a Date, Time, or parseable String to an ISO-8601 date string.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Date, Time, String, nil` |  |
!!! success "Returns"

    **Type:** `String, nil`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:79`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L79)

---

### `.now()`


!!! success "Returns"

    **Type:** `String`

    

    Current UTC timestamp, ISO-8601

??? info "Source Location"
    [`lib/sqa/store/base.rb:89`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L89)

---

## 🔨 Instance Methods

### `#migrations()`

Ordered, append-only DDL batches. See {Base#migrations}.


!!! success "Returns"

    **Type:** `Array<String>`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:489`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L489)

---

### `#create_portfolio(**attributes)`

Creates a portfolio.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `attributes` | `Hash` | name:, kind: and the optional initial_cash:,
commission:, description:, broker:, currency:, opened_on: (see {NewPortfolio}) |
!!! success "Returns"

    **Type:** `Integer`

    

    The new portfolio's id

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:555`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L555)

---

### `#portfolio(name)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `name` | `String` |  |
!!! success "Returns"

    **Type:** `Hash, nil`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:559`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L559)

---

### `#portfolio_by_id(id)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` |  |
!!! success "Returns"

    **Type:** `Hash, nil`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:563`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L563)

---

### `#portfolios(kind: = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `kind` | `String, nil` | Restrict to one of {KINDS} |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:567`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L567)

---

### `#delete_portfolio(id)`

Deletes a portfolio and, by cascade, its trades, positions, and
valuations.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` |  |
!!! success "Returns"

    **Type:** `Integer`

    

    Rows deleted

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:579`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L579)

---

### `#record_trade(portfolio_id:, **trade)`

Records a trade and applies it to the portfolio's cash and positions,
atomically.

Trades are the source of truth; the `positions` table is a materialized
view maintained here and rebuildable via {#rebuild_positions!}.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio_id` | `Integer` |  |
    | `trade` | `Hash` | ticker:, action:, shares:, price: and the optional
commission:, traded_on:, note: (see {TradeRequest}) |
!!! success "Returns"

    **Type:** `Integer`

    

    The new trade's id

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:599`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L599)

---

### `#watch(portfolio_id, ticker:, price:, notional: = DEFAULT_WATCH_NOTIONAL, on: = Date.today)`

Adds a stock to a watchlist at equal notional value.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio_id` | `Integer` |  |
    | `ticker` | `String` |  |
    | `price` | `Numeric` | Price on the day the stock was added |
    | `notional` | `Float` | Dollar value to notionally allocate |
    | `on` | `Date, String` |  |
!!! success "Returns"

    **Type:** `Integer`

    

    The new trade's id

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:616`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L616)

---

### `#trades(portfolio_id, ticker: = nil)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio_id` | `Integer` |  |
    | `ticker` | `String, nil` | Restrict to a single symbol |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    Trades in chronological order

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:630`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L630)

---

### `#positions(portfolio_id)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio_id` | `Integer` |  |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:644`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L644)

---

### `#position(portfolio_id, ticker)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio_id` | `Integer` |  |
    | `ticker` | `String` |  |
!!! success "Returns"

    **Type:** `Hash, nil`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:649`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L649)

---

### `#rebuild_positions!(portfolio_id)`

Recomputes every position from the trade history, discarding the
materialized rows first.

Use this to verify the `positions` table has not drifted from `trades`,
or after editing trades directly.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio_id` | `Integer` |  |
!!! success "Returns"

    **Type:** `Integer`

    

    Number of open positions after the rebuild

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:661`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L661)

---

### `#record_valuation(portfolio_id:, cash:, positions_value:, valued_on: = Date.today)`

Records a portfolio's value on a date. Re-recording the same date
overwrites it, so a re-run of a valuation job is idempotent.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio_id` | `Integer` |  |
    | `cash` | `Float` |  |
    | `positions_value` | `Float` |  |
    | `valued_on` | `Date, String` |  |
!!! success "Returns"

    **Type:** `Float`

    

    The total value written

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:681`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L681)

---

### `#valuations(portfolio_id)`

The equity curve, oldest first.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio_id` | `Integer` |  |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:701`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L701)

---

### `#save_portfolio(portfolio, as:, **options)`

Persists an in-memory {SQA::Portfolio}.

{SQA::Backtest} and {SQA::GeneticProgram} create thousands of throwaway
portfolios, so nothing is ever written implicitly — persistence only
happens through this call.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `portfolio` | `SQA::Portfolio` | The object to persist |
    | `as` | `String` | Name to store it under |
    | `options` | `Hash` | kind: (one of {KINDS}; default 'simulated') and
replace: (overwrite an existing portfolio of that name; default false) |
!!! success "Returns"

    **Type:** `Integer`

    

    The portfolio's id

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:790`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L790)

---

### `#load_portfolio(name)`

Rebuilds an in-memory {SQA::Portfolio} from stored state (see {Rows.restore}).

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `name` | `String` |  |
!!! success "Returns"

    **Type:** `SQA::Portfolio`

    

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:811`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L811)

---

### `#copy_portfolio(id, as:, kind: = nil, history: = nil, initial_cash: = nil)`

Copies a portfolio, optionally into a different kind.

Two copy modes, because they mean different things:

- `:trades` replays the full trade history into the new portfolio, so
  cash and positions are re-derived exactly.
- `:positions` carries only the *current* holdings across, as `open`
  rows — the new portfolio holds the same stocks with the same cost
  basis but claims no trade history.

The default depends on the target kind, and the defaults are the
cautious reading:

- Copying **into `real`** defaults to `:positions`. Replaying simulated
  trades into a real portfolio would assert that trades happened with
  real money when they did not; `open` states the holding without
  fabricating its history. Pass `history: :trades` to override.
- Copying **into `watchlist`** is always `:positions` — a watchlist has
  no trades to hold, only members.
- Everything else defaults to `:trades`.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` | Source portfolio |
    | `as` | `String` | Name for the copy; must be unused |
    | `kind` | `String, nil` | Target kind; defaults to the source's |
    | `history` | `Symbol, nil` | `:trades` or `:positions` |
    | `initial_cash` | `Float, nil` | Starting cash; defaults to the source's |
!!! success "Returns"

    **Type:** `Integer`

    

    The new portfolio's id

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:849`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L849)

---

### `#export_portfolio(id)`

Builds a self-contained document describing one portfolio.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` |  |
!!! success "Returns"

    **Type:** `Hash`

    

    Portfolio, trades, positions, and valuations

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:869`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L869)

---

### `#export_portfolio_to_file(id, path)`

Writes {#export_portfolio} to a file as pretty JSON.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` |  |
    | `path` | `String, Pathname` |  |
!!! success "Returns"

    **Type:** `Pathname`

    

    The file written

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:888`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L888)

---

### `#backup_portfolio(id, dir, at: = Time.now)`

Writes a timestamped export into a directory.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` |  |
    | `dir` | `String, Pathname` |  |
    | `at` | `Time` | Timestamp for the filename |
!!! success "Returns"

    **Type:** `Pathname`

    

    The file written

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:898`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L898)

---

### `#import_portfolio(source, as: = nil, kind: = nil)`

Imports a portfolio from a document or a file written by
{#export_portfolio_to_file}.

The document's `format` and `version` keys are verified before anything
is read out of it, so pointing this at an unrelated JSON file fails
loudly instead of producing an empty portfolio.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `Hash, String, Pathname` | Document or path to one |
    | `as` | `String, nil` | Rename on import; required if the name is taken |
    | `kind` | `String, nil` | Re-kind on import |
!!! success "Returns"

    **Type:** `Integer`

    

    The new portfolio's id

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:916`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L916)

---

### `#update_portfolio(id, **attrs)`

Updates a portfolio's editable attributes.

Cash and positions are never edited here — they are consequences of the
trade history. Change them by recording trades.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `id` | `Integer` |  |
    | `attrs` | `Hash` | Any of :name, :kind, :description, :broker,
:currency, :commission, :opened_on, :closed_on |
!!! success "Returns"

    **Type:** `Hash`

    

    The updated portfolio row

??? info "Source Location"
    [`lib/sqa/store/portfolio.rb:716`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L716)

---

### `#path()`


!!! success "Returns"

    **Type:** `Pathname`

    

    Absolute path to the SQLite database file

??? info "Source Location"
    [`lib/sqa/store/base.rb:24`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L24)

---

### `#db()`


!!! success "Returns"

    **Type:** `SQLite3::Database`

    

    The open connection

??? info "Source Location"
    [`lib/sqa/store/base.rb:27`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L27)

---

### `#initialize(path)`

Opens (creating if necessary) the database and brings its schema up to
date.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `path` | `String, Pathname` | Path to the SQLite file |
!!! success "Returns"

    **Type:** `Base`

    

    a new instance of Base

??? info "Source Location"
    [`lib/sqa/store/base.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L33)

---

### `#schema_version()`


!!! success "Returns"

    **Type:** `Integer`

    

    The schema version currently recorded in the file

??? info "Source Location"
    [`lib/sqa/store/base.rb:52`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L52)

---

### `#closed?()`


!!! success "Returns"

    **Type:** `Boolean`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L55)

---

### `#close()`

Closes the connection. Safe to call more than once.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/store/base.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L60)

---

### `#transaction()`

Runs a block inside a transaction, joining an outer transaction rather
than nesting (SQLite has no nested transactions).


!!! success "Returns"

    **Type:** `Object`

    

    the block's value

??? info "Source Location"
    [`lib/sqa/store/base.rb:69`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/base.rb#L69)

---

## 📝 Attributes

