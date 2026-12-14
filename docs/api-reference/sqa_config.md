# 📦 SQA::Config

!!! note "Description"
    Configuration class for SQA settings.
    
    Subclasses {MywayConfig::Base} so that configuration is sourced from the
    bundled defaults, XDG user config, project config, and environment
    variables automatically, while retaining the historical SQA public API
    (property translations, boolean coercion, file load/dump).

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)
    
    **Inherits from:** `MywayConfig::Base`

## 🏭 Class Methods

### `.reset()`

Resets the configuration to freshly-loaded values and assigns it to
SQA.config.


!!! success "Returns"

    **Type:** `SQA::Config`

    

    The new config instance

??? info "Source Location"
    [`lib/sqa/config.rb:269`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L269)

---

### `.initialized?()`

Returns whether the configuration has been initialized.


!!! success "Returns"

    **Type:** `Boolean`

    

    true if reset has been called

??? info "Source Location"
    [`lib/sqa/config.rb:277`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L277)

---

## 🔨 Instance Methods

### `#command()`


!!! success "Returns"

    **Type:** `String, nil`

    

    Current command (nil, 'analysis', or 'web')

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#command=(value)`


!!! success "Returns"

    **Type:** `String, nil`

    

    Current command (nil, 'analysis', or 'web')

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#config_file()`


!!! success "Returns"

    **Type:** `String, nil`

    

    Path to an explicit configuration file

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#config_file=(value)`


!!! success "Returns"

    **Type:** `String, nil`

    

    Path to an explicit configuration file

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#dump_config()`


!!! success "Returns"

    **Type:** `String, nil`

    

    Path to dump the current configuration

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#dump_config=(value)`


!!! success "Returns"

    **Type:** `String, nil`

    

    Path to dump the current configuration

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#data_dir()`


!!! success "Returns"

    **Type:** `String`

    

    Directory for data storage (default: ~/sqa_data)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#data_dir=(value)`


!!! success "Returns"

    **Type:** `String`

    

    Directory for data storage (default: ~/sqa_data)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#database_filename()`


!!! success "Returns"

    **Type:** `String`

    

    Market database filename, relative to data_dir (default: sqa.db)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#database_filename=(value)`


!!! success "Returns"

    **Type:** `String`

    

    Market database filename, relative to data_dir (default: sqa.db)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#portfolio_database_filename()`


!!! success "Returns"

    **Type:** `String`

    

    Portfolio database filename, relative to data_dir (default: portfolio.db)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#portfolio_database_filename=(value)`


!!! success "Returns"

    **Type:** `String`

    

    Portfolio database filename, relative to data_dir (default: portfolio.db)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#portfolio_filename()`


!!! success "Returns"

    **Type:** `String`

    

    Portfolio CSV filename for import/export (default: portfolio.csv)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#portfolio_filename=(value)`


!!! success "Returns"

    **Type:** `String`

    

    Portfolio CSV filename for import/export (default: portfolio.csv)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#trades_filename()`


!!! success "Returns"

    **Type:** `String`

    

    Trades CSV filename for import/export (default: trades.csv)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#trades_filename=(value)`


!!! success "Returns"

    **Type:** `String`

    

    Trades CSV filename for import/export (default: trades.csv)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#log_level()`


!!! success "Returns"

    **Type:** `Symbol`

    

    Log level (:debug, :info, :warn, :error, :fatal)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#log_level=(value)`


!!! success "Returns"

    **Type:** `Symbol`

    

    Log level (:debug, :info, :warn, :error, :fatal)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#debug()`


!!! success "Returns"

    **Type:** `Boolean`

    

    Enable debug mode

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#debug=(value)`


!!! success "Returns"

    **Type:** `Boolean`

    

    Enable debug mode

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#verbose()`


!!! success "Returns"

    **Type:** `Boolean`

    

    Enable verbose output

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#verbose=(value)`


!!! success "Returns"

    **Type:** `Boolean`

    

    Enable verbose output

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#plotting_library()`


!!! success "Returns"

    **Type:** `Symbol`

    

    Plotting library to use (:gruff)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#plotting_library=(value)`


!!! success "Returns"

    **Type:** `Symbol`

    

    Plotting library to use (:gruff)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#lazy_update()`


!!! success "Returns"

    **Type:** `Boolean`

    

    Skip API updates if cached data exists

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#lazy_update=(value)`


!!! success "Returns"

    **Type:** `Boolean`

    

    Skip API updates if cached data exists

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#price_recheck_minutes()`


!!! success "Returns"

    **Type:** `Integer`

    

    Minutes before re-asking a price source about a ticker (default: 30; 0 disables)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#price_recheck_minutes=(value)`


!!! success "Returns"

    **Type:** `Integer`

    

    Minutes before re-asking a price source about a ticker (default: 30; 0 disables)

??? info "Source Location"
    [`lib/sqa/config.rb:72`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L72)

---

### `#initialize(source = nil)`

Creates a new Config instance.

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `source` | `nil, String, Pathname, Hash` | configuration source
- nil: bundled defaults + XDG/project/env overrides
- String/Pathname: path to a YAML config file
- Hash: programmatic overrides (legacy keys are translated) |
!!! success "Returns"

    **Type:** `Config`

    

    a new instance of Config

??? info "Source Location"
    [`lib/sqa/config.rb:138`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L138)

---

### `#debug?()`

Returns whether debug mode is enabled.


!!! success "Returns"

    **Type:** `Boolean`

    

    true if debug mode is on

??? info "Source Location"
    [`lib/sqa/config.rb:145`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L145)

---

### `#verbose?()`

Returns whether verbose mode is enabled.


!!! success "Returns"

    **Type:** `Boolean`

    

    true if verbose mode is on

??? info "Source Location"
    [`lib/sqa/config.rb:149`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L149)

---

### `#from_file()`

Loads configuration from the file named by {#config_file}.
Supports YAML (.yml, .yaml), TOML (.toml), and JSON (.json).


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/config.rb:158`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L158)

---

### `#dump_file()`

Writes the current configuration to the file named by {#config_file}.
Format is determined by the file extension.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/config.rb:177`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L177)

---

### `#inject_additional_properties()`

Injects additional properties registered by plugins.


!!! success "Returns"

    **Type:** `void`

    

??? info "Source Location"
    [`lib/sqa/config.rb:199`](https://github.com/madbomber/sqa/blob/main/lib/sqa/config.rb#L199)

---

## 📝 Attributes

### 🔄 `command` <small>read/write</small>

### 🔄 `config_file` <small>read/write</small>

### 🔄 `dump_config` <small>read/write</small>

### 🔄 `data_dir` <small>read/write</small>

### 🔄 `database_filename` <small>read/write</small>

### 🔄 `portfolio_database_filename` <small>read/write</small>

### 🔄 `portfolio_filename` <small>read/write</small>

### 🔄 `trades_filename` <small>read/write</small>

### 🔄 `log_level` <small>read/write</small>

### 🔄 `debug` <small>read/write</small>

### 🔄 `verbose` <small>read/write</small>

### 🔄 `plotting_library` <small>read/write</small>

### 🔄 `lazy_update` <small>read/write</small>

### 🔄 `price_recheck_minutes` <small>read/write</small>

