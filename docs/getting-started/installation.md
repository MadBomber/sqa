# Installation Guide

This guide walks you through installing SQA and all its dependencies.

## System Requirements

- **Ruby**: 4.0 or higher
- **Operating System**: Linux, macOS, or Windows (with WSL)
- **Disk Space**: ~100MB for gem and dependencies
- **Internet**: Required for downloading stock data

## Step 1: Install TA-Lib

SQA requires the TA-Lib C library for technical analysis calculations.

### Linux (Ubuntu/Debian)

```bash
# Download and extract TA-Lib source
cd /tmp
wget http://prdownloads.sourceforge.net/ta-lib/ta-lib-0.4.0-src.tar.gz
tar -xzf ta-lib-0.4.0-src.tar.gz

# Compile and install
cd ta-lib
./configure --prefix=/usr/local
make
sudo make install

# Create symlink for compatibility
cd /usr/local/lib
sudo ln -s libta_lib.so libta-lib.so
sudo ldconfig

# Set library path (add to ~/.bashrc for persistence)
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
```

### macOS

```bash
# Using Homebrew
brew install ta-lib
```

### Verify Installation

```bash
# Linux: check that TA-Lib is installed
ls -la /usr/local/lib/libta*

# Should show files like:
# libta_lib.a
# libta_lib.so
# libta-lib.so   (the symlink created above; this is the name sqa-tai loads)

# macOS: sqa-tai loads the library from Homebrew's prefix
ls -la $(brew --prefix)/lib/libta-lib.*
```

## Step 2: Install SQA Gem

### From RubyGems (Recommended)

```bash
gem install sqa
```

### From Source

```bash
# Clone the repository
git clone https://github.com/madbomber/sqa.git
cd sqa

# Install dependencies
bundle install

# Build and install the gem locally
gem build sqa.gemspec
gem install ./sqa-*.gem
```

There is no Rakefile. Inside the SQA workspace the same steps are
`asgard build` and `asgard install`.

## Step 3: Verify Installation

Test that SQA is installed correctly:

```bash
# Launch the SQA console
sqa-console

# In the console, try:
SQA::VERSION  # Should display the version number
SQAI.methods.grep(/^[a-z]/).sort  # List available indicators
SQAI.sma([1.0, 2.0, 3.0, 4.0, 5.0], period: 3)  # Confirms TA-Lib loads
```

Expected output:
```ruby
=> "0.4.1"  # Version number (yours may differ)

=> [:accbands, :ad, :adosc, :adx, :adxr, ...]  # 150+ indicators

=> [2.0, 3.0, 4.0]  # TA-Lib is working
```

## Step 4: Configure API Access (Optional)

To download live stock data, you'll need an FMP (Financial Modeling Prep)
API key — the default price source. Yahoo Finance is used as an automatic
fallback and needs no key.

### Get API Key

1. Visit [Financial Modeling Prep](https://site.financialmodelingprep.com/)
2. Sign up for a free API key (~250 requests/day)
3. Copy your API key

### Set Environment Variable

```bash
# Temporary (current session)
export FMP_API_KEY="your_api_key_here"

# Permanent (add to ~/.bashrc or ~/.zshrc)
echo 'export FMP_API_KEY="your_api_key_here"' >> ~/.bashrc
source ~/.bashrc
```

Alpha Vantage is still supported via `source: :alpha_vantage`; set
`AV_API_KEY` (or `ALPHAVANTAGE_API_KEY`) if you want to use it.

### Alternative: Configuration File

Create `~/.config/sqa/sqa.yml`:

```yaml
data_dir: ~/sqa_data      # holds sqa.db (market data) and portfolio.db
debug: false
verbose: false
```

API keys are read from environment variables, not the config file.

## Troubleshooting

### TA-Lib Not Found

**Error**: `Technical indicators require TA-Lib to be installed. Please install libta-lib system library.`

SQA still loads without TA-Lib (so stock data can be fetched), but any
`SQAI` call raises this error. Run with `ruby -w` to see why the library
failed to load.

**Solution**: Make sure TA-Lib is installed (see Step 1) and, on Linux, that
`libta-lib.so` exists and `LD_LIBRARY_PATH` is set:

```bash
export LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
```

### Permission Denied During Installation

**Error**: `Permission denied @ dir_s_mkdir`

**Solution**: Use `sudo` for system-wide installation:

```bash
sudo gem install sqa
```

Or install to user directory:

```bash
gem install --user-install sqa
```

### Ruby Version Too Old

**Error**: `sqa requires Ruby version >= 4.0`

**Solution**: Update Ruby using rbenv or rvm:

```bash
# Using rbenv
rbenv install 4.0.0
rbenv global 4.0.0

# Using rvm
rvm install 4.0.0
rvm use 4.0.0 --default
```

### Bundle Install Fails

**Error**: Various dependency errors

**Solution**: Update bundler and try again:

```bash
gem update --system
gem install bundler
bundle install
```

## Next Steps

Now that you have SQA installed:

1. **[Quick Start Guide](quick-start.md)** - Run your first analysis
2. **[Core Concepts](../concepts/index.md)** - Understand SQA's architecture
3. **[Trading Strategies](../strategies/index.md)** - Explore built-in strategies

## Additional Dependencies

SQA automatically installs these dependencies:

- `sqa-tai` - TA-Lib wrapper for indicators
- `sqlite3` - Backing store for `sqa.db` and `portfolio.db`
- `faraday` - HTTP client for API calls
- `myway_config` - XDG-aware configuration (YAML/TOML/JSON, `SQA_*` env vars)
- `hashie` - Enhanced hash objects
- `lite-statistics` - Statistics helpers on Arrays
- `tty-table` - Terminal table formatting
- `kbs` - Knowledge-based strategy framework (RETE engine and blackboards)
- `toml-rb` - TOML configuration support

`SQA::DataFrame` is pure Ruby; there is no Polars or Rust dependency.

For development, you may also want:

- `amazing_print` - Pretty printing
- `debug_me` - Debugging utilities
- `minitest` / `minitest-mock` - Testing framework
- `simplecov` - Code coverage

## Supported Platforms

SQA has been tested on:

- ✅ Ubuntu 20.04+
- ✅ Debian 11+
- ✅ macOS 12+ (Monterey and later)
- ✅ Fedora 35+
- ⚠️ Windows (via WSL recommended)

---

Having issues? Check our [GitHub Issues](https://github.com/madbomber/sqa/issues) or create a new one.
