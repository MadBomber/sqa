# 📦 SQA::SectorAnalyzer

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/sector_analyzer.rb:26`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L26)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.default_db_dir()`

Where the per-sector KBS blackboard databases live unless a caller says
otherwise: a `sectors/` directory beside sqa.db and portfolio.db, so they
follow SQA_DATA_DIR like every other SQA database.


!!! success "Returns"

    **Type:** `String`

    

??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:103`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L103)

---

## 🔨 Instance Methods

### `#blackboards()`

Returns the value of attribute blackboards.




??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:96`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L96)

---

### `#stocks_by_sector()`

Returns the value of attribute stocks_by_sector.




??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:96`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L96)

---

### `#initialize(db_dir: = self.class.default_db_dir)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `db_dir` | `String, Pathname` | Directory for the `<sector>.db` files |
!!! success "Returns"

    **Type:** `SectorAnalyzer`

    

    a new instance of SectorAnalyzer

??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:106`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L106)

---

### `#add_stock(stock, sector:)`

Add a stock to sector analysis

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `stock` | `SQA::Stock, String` | Stock object or ticker |
    | `sector` | `Symbol` | Sector classification |


??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:126`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L126)

---

### `#discover_sector_patterns(sector, stocks)`

Discover patterns for an entire sector

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `sector` | `Symbol` | Sector to analyze |
    | `stocks` | `Array<SQA::Stock>` | Stock objects to analyze |
    | `options` | `Hash` | Pattern discovery options |
!!! success "Returns"

    **Type:** `Array<Hash>`

    

    Sector-wide patterns

??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:150`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L150)

---

### `#detect_sector_regime(sector, stocks)`

Detect sector regime

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `sector` | `Symbol` | Sector to analyze |
    | `stocks` | `Array<SQA::Stock>` | Stock objects |
!!! success "Returns"

    **Type:** `Hash`

    

    Sector regime information

??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:171`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L171)

---

### `#query_sector(sector, fact_type, pattern = {})`

Query sector blackboard

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `sector` | `Symbol` | Sector to query |
    | `fact_type` | `Symbol` | Type of fact to query |
    | `pattern` | `Hash` | Pattern to match |
!!! success "Returns"

    **Type:** `Array<KBS::Fact>`

    

    Matching facts

??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:197`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L197)

---

### `#print_sector_summary(sector)`

Print sector summary

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `sector` | `Symbol` | Sector to summarize |


??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:206`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L206)

---

## 📝 Attributes

### 👁️ `blackboards` <small>read-only</small>

Returns the value of attribute blackboards.

### 👁️ `stocks_by_sector` <small>read-only</small>

Returns the value of attribute stocks_by_sector.

