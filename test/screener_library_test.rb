# test/screener_library_test.rb
# frozen_string_literal: true

require_relative 'test_helper'

class ScreenerLibraryTest < Minitest::Test
  SCREENS = <<~YAML
    rising:
      description: Closed above yesterday
      where: close > close_prev
      order: roc_1 DESC
      limit: 5
      columns: rsi_14
    everything:
      description: No condition at all
  YAML

  def setup
    @dir   = Dir.mktmpdir('sqa-screens')
    @path  = File.join(@dir, 'screens.yml')
    @store = SQA::Store::Market.new(File.join(@dir, 'sqa.db'))
    File.write(@path, SCREENS)
    seed('up', 1.0)
    seed('down', -1.0)
  end

  def teardown
    @store.close
    FileUtils.remove_entry(@dir)
  end

  def seed(ticker, step)
    rows = (0...30).map do |day|
      close = 100.0 + (step * day)
      { 'timestamp' => (Date.new(2024, 1, 1) + day).iso8601, 'open_price' => close, 'high_price' => close + 1,
        'low_price' => close - 1, 'close_price' => close, 'adj_close_price' => close, 'volume' => 1_000 }
    end
    @store.save_stock(ticker:, source: :test)
    @store.save_prices(ticker, rows)
  end

  def library(text = nil)
    File.write(@path, text) if text
    SQA::Screener::Library.new(@path)
  end

  def named(name, **) = SQA::Screener.named(name, path: @path, store: @store, **)

  def tickers(screener) = screener.run.map { it['ticker'] }

  def test_names_in_file_order
    assert_equal %w[rising everything], library.names
  end

  def test_fetch_returns_the_screen
    screen = library.fetch(:rising)

    assert_equal 'rising', screen.name
    assert_equal 'Closed above yesterday', screen.description
    assert_equal 'close > close_prev', screen.where
    assert_equal 5, screen.limit
  end

  def test_named_builds_the_saved_screener
    screener = named('rising')

    assert_equal 'SELECT * FROM screen WHERE (close > close_prev) ORDER BY roc_1 DESC LIMIT 5', screener.sql
    assert_equal %w[ticker timestamp close close_prev roc_1 rsi_14], screener.names
    assert_equal %w[up], tickers(screener)
  end

  def test_overrides_replace_saved_keywords
    screener = named('rising', where: 'close < close_prev', limit: 1)

    assert_equal 'SELECT * FROM screen WHERE (close < close_prev) ORDER BY roc_1 DESC LIMIT 1', screener.sql
    assert_equal %w[down], tickers(screener)
  end

  def test_overrides_choose_the_universe
    assert_equal %w[down], tickers(named('everything', tickers: ['down']))
  end

  def test_screen_without_keywords_keeps_every_row
    assert_equal 'SELECT * FROM screen', named('everything').sql
  end

  def test_unknown_name_lists_the_screens
    error = assert_raises(KeyError) { named('nope') }

    assert_match(/have: rising, everything/, error.message)
  end

  def test_missing_file_raises
    error = assert_raises(ArgumentError) { SQA::Screener::Library.new(File.join(@dir, 'absent.yml')) }

    assert_match(/no screens file/, error.message)
  end

  def test_unknown_key_raises
    error = assert_raises(ArgumentError) { library("bad:\n  sort: close\n") }

    assert_match(/unknown keys: sort/, error.message)
  end

  def test_malformed_documents_raise
    assert_raises(ArgumentError) { library("- just\n- a list\n") }
    assert_raises(ArgumentError) { library("bad: close > 1\n") }
  end

  def test_invalid_yaml_raises_argument_error
    error = assert_raises(ArgumentError) { library("rising:\n  where: [unclosed\n") }

    assert_match(/is not valid YAML/, error.message)
  end

  def test_empty_file_has_no_screens
    assert_empty library('').names
  end

  def default_path(env = {}, configured: nil) = SQA::Screener::Library.default_path(env, configured:).to_s

  def test_default_path_follows_xdg
    assert_equal '/xdg/sqa/screens.yml', default_path({ 'XDG_CONFIG_HOME' => '/xdg' })
    assert_equal File.join(Dir.home, '.config/sqa/screens.yml'), default_path
  end

  def test_configured_screens_file_wins
    assert_equal '/mine/screens.yml', default_path({ 'XDG_CONFIG_HOME' => '/xdg' }, configured: '/mine/screens.yml')
    assert_equal File.join(Dir.home, 'my.yml'), default_path(configured: '~/my.yml')
  end

  def test_empty_configured_screens_file_falls_back
    assert_equal '/xdg/sqa/screens.yml', default_path({ 'XDG_CONFIG_HOME' => '/xdg' }, configured: '')
  end

  def test_sqa_screens_file_env_sets_the_config
    saved = ENV.fetch('SQA_SCREENS_FILE', nil)
    ENV['SQA_SCREENS_FILE'] = '~/from_env.yml'

    assert_equal File.join(Dir.home, 'from_env.yml'), SQA::Config.new.screens_file
  ensure
    saved ? ENV['SQA_SCREENS_FILE'] = saved : ENV.delete('SQA_SCREENS_FILE')
  end

  def test_screens_file_is_unset_by_default
    skip 'SQA_SCREENS_FILE is set in this environment' if ENV.key?('SQA_SCREENS_FILE')

    assert_nil SQA::Config.new.screens_file
  end
end
