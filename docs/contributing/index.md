# Contributing to SQA

Thank you for your interest in contributing to SQA!

## Ways to Contribute

- Report bugs
- Suggest features
- Improve documentation
- Submit pull requests
- Write tests

## Getting Started

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests
5. Submit a pull request

## Development Setup

```bash
git clone https://github.com/madbomber/sqa.git
cd sqa
bundle install
```

Requires Ruby 4.0+ and the TA-Lib C library (see the
[Installation Guide](../getting-started/installation.md)). There is no
Rakefile: development tasks run through [asgard](https://github.com/MadBomber/asgard)
(`asgard help` lists them), with plain `bundle exec` equivalents shown below.

## Running Tests

Tests use minitest 6 (never rake).

```bash
# Run all tests (SimpleCov coverage report written to coverage/)
asgard test            # or: bundle exec minitest

# Run specific test file
ruby -Ilib:test test/strategy/rsi_test.rb

# View coverage
open coverage/index.html

# Run every quality gate (tests, RuboCop, Flog, Flay, Reek, ...); must show no FAIL
asgard quality
```

Integration tests that hit the network are skipped unless
`RUN_INTEGRATION_TESTS=1` is set.

## Code Style

- Follow Ruby community style guidelines (`asgard rubocop_check`; `asgard rubocop_fix` auto-corrects)
- Use meaningful variable names
- Add comments for complex logic
- Keep methods focused and small
- New technical indicators belong in the [sqa-tai](https://github.com/MadBomber/sqa-tai) gem, not in sqa

## Pull Request Process

1. Update documentation
2. Add tests for new features
3. Ensure all tests pass and `asgard quality` shows no FAIL
4. Update CHANGELOG.md
5. Submit PR with clear description

## Questions?

Open an issue on GitHub or start a discussion.
