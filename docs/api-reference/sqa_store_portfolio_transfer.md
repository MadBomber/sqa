# 🔧 SQA::Store::Portfolio::Transfer

!!! note "Description"
    Copying, saving and loading {SQA::Portfolio} objects, import, export
    and backup.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store/portfolio.rb:761`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store/portfolio.rb#L761)

## 🔨 Instance Methods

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

## 📝 Attributes

