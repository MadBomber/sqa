# 🔧 SQA::Store

!!! note "Description"
    SQLite-backed persistence for SQA, split across two database files.
    
    The split is along a single axis — whether the data can be re-fetched:
    
    - **`sqa.db`** ({Market}) holds stock metadata, daily price history, and
      the ticker universe. All of it is derived from upstream APIs, so the file
      is disposable: delete it and the next run refills it.
    - **`portfolio.db`** ({Portfolio}) holds portfolios, trades, positions, and
      valuation history. None of it can be re-fetched from anywhere.
    
    Keeping them apart means "clear the price cache" can never endanger a trade
    record. The cost is that `trades.ticker` is a soft reference to
    `stocks.ticker` rather than a foreign key, since SQLite does not enforce
    foreign keys across attached databases.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/store.rb:29`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store.rb#L29)

## 🏭 Class Methods

### `.market()`

The market data store, opened lazily against the configured path.


!!! success "Returns"

    **Type:** `SQA::Store::Market`

    

??? info "Source Location"
    [`lib/sqa/store.rb:34`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store.rb#L34)

---

### `.portfolio()`

The portfolio store, opened lazily against the configured path.


!!! success "Returns"

    **Type:** `SQA::Store::Portfolio`

    

??? info "Source Location"
    [`lib/sqa/store.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store.rb#L39)

---

### `.market_path()`


!!! success "Returns"

    **Type:** `Pathname`

    

    Configured location of `sqa.db`

??? info "Source Location"
    [`lib/sqa/store.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store.rb#L42)

---

### `.portfolio_path()`


!!! success "Returns"

    **Type:** `Pathname`

    

    Configured location of `portfolio.db`

??? info "Source Location"
    [`lib/sqa/store.rb:45`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store.rb#L45)

---

### `.reset!()`

Closes both stores and drops the memoized handles, so the next call
reopens against whatever the configuration now says.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/store.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/store.rb#L51)

---

## 📝 Attributes

