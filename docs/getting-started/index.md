# Getting Started with SQA

Welcome to SQA! This guide will help you get up and running with stock market technical analysis in just a few minutes.

## What You'll Learn

In this section, you'll learn how to:

- Install SQA and its dependencies
- Configure your environment for data access
- Run your first analysis
- Use the interactive console
- Understand the basic workflow

## Prerequisites

Before you begin, make sure you have:

- **Ruby 4.0+** installed on your system
- **TA-Lib C library** (for technical indicators)
- **(Optional) Alpaca API keys** (free Basic plan) for the default price source; FMP, Yahoo Finance (keyless) and Alpha Vantage are fallbacks

## Quick Navigation

<div class="grid cards" markdown>

-   :material-download:{ .lg .middle } __Installation__

    ---

    Install SQA and set up TA-Lib for technical analysis

    [:octicons-arrow-right-24: Installation Guide](installation.md)

-   :material-rocket-launch:{ .lg .middle } __Quick Start__

    ---

    Get your first analysis running in minutes

    [:octicons-arrow-right-24: Quick Start Guide](quick-start.md)

</div>

## Typical Workflow

Here's the typical workflow when using SQA:

![Getting Started Workflow](../assets/images/getting-started-workflow.svg)

## What's Next?

Once you've completed the getting started guides, you can explore:

- **[Core Concepts](../concepts/index.md)** - Deep dive into SQA's architecture
- **[Technical Indicators](../indicators/index.md)** - Learn about the 150+ indicators
- **[Trading Strategies](../strategies/index.md)** - Explore built-in and custom strategies
- **[Advanced Features](../advanced/index.md)** - Portfolio management, backtesting, and more

## Need Help?

If you run into issues:

1. Check the [Troubleshooting](#troubleshooting) section below
2. Review the [Requirements](../requirements.md) page
3. Visit our [GitHub Issues](https://github.com/madbomber/sqa/issues)

## Troubleshooting

### Common Issues

**Ruby Version Too Old**
```bash
ruby --version  # Should be 4.0 or higher
rbenv install 4.0.0  # Or: rvm install ruby-4.0.0
```

**TA-Lib Not Found**
```bash
# See the Installation guide for TA-Lib setup
# Quick check (macOS / Homebrew):
ls $(brew --prefix)/lib/libta-lib.*
# Quick check (Linux):
ls /usr/local/lib/libta*
```

**API Key Issues**
```bash
# Set your Alpaca keys (default price source)
export APCA_API_KEY_ID="your_key_id"
export APCA_API_SECRET_KEY="your_secret_key"
# Optional: FMP key, the first fallback
export FMP_API_KEY="your_key_here"
# Optional: Alpha Vantage key, used only as a last-resort fallback
export AV_API_KEY="your_key_here"
# Or add to ~/.bashrc for persistence
```

---

Ready to install? Let's get started with the **[Installation Guide](installation.md)**!
