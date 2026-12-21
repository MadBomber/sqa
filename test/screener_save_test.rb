# test/screener_save_test.rb
# frozen_string_literal: true

require_relative 'test_helper'

class ScreenerSaveTest < Minitest::Test
  EXISTING = <<~YAML
    # My screens. Keep these comments.

    # --- trend
    rising:
      description: Closed above yesterday
      where: close > close_prev

    # --- volume
    busy:
      description: Heavy volume
      where: volume > 2 * sma_20_volume
  YAML

  def setup
    @dir   = Dir.mktmpdir('sqa-save')
    @path  = File.join(@dir, 'screens.yml')
    @store = SQA::Store::Market.new(File.join(@dir, 'sqa.db'))
  end

  def teardown
    @store.close
    FileUtils.remove_entry(@dir)
  end

  def screener(where = 'rsi_14 < 30', **) = SQA::Screener.new(where, store: @store, **)

  def saved(name) = SQA::Screener::Library.new(@path).fetch(name)

  def test_save_creates_the_file_and_its_directory
    path   = File.join(@dir, 'new', 'screens.yml')
    screen = screener(order: 'rsi_14', limit: 5).save(:oversold, description: 'RSI under 30', path:)

    assert_equal 'oversold', screen.name
    loaded = SQA::Screener::Library.new(path).fetch(:oversold)
    assert_equal ['RSI under 30', 'rsi_14 < 30', 'rsi_14', 5], loaded.to_h.values_at(:description, :where, :order, :limit)
  end

  def test_save_appends_and_keeps_the_file
    File.write(@path, EXISTING)
    screener.save(:oversold, path: @path)

    text = File.read(@path)
    assert text.start_with?(EXISTING), 'the existing text is kept as it was'
    assert_equal %w[rising busy oversold], SQA::Screener::Library.new(@path).names
  end

  def test_saved_screen_runs_the_same
    original = screener('close > sma_20', order: 'roc_1 DESC', limit: 3, columns: 'volume')
    original.save(:momentum, path: @path)

    assert_equal original.sql, SQA::Screener.named(:momentum, path: @path, store: @store).sql
    assert_equal original.names, SQA::Screener.named(:momentum, path: @path, store: @store).names
  end

  def test_only_requested_columns_are_saved
    screener(columns: 'volume, atr_14').save(:with_columns, path: @path)
    screener.save(:without_columns, path: @path)

    assert_equal 'volume atr_14', saved(:with_columns).columns
    assert_nil saved(:without_columns).columns
    refute_match(/columns/, File.read(@path).split('without_columns:').last)
  end

  def test_taken_name_is_refused
    File.write(@path, EXISTING)

    error = assert_raises(ArgumentError) { screener.save(:rising, path: @path) }
    assert_match(/replace: true/, error.message)
    assert_equal EXISTING, File.read(@path)
  end

  def test_replace_swaps_only_that_screen
    File.write(@path, EXISTING)
    screener('close < close_prev').save(:rising, description: 'Now falling', path: @path, replace: true)

    text = File.read(@path)
    assert_includes text, "# --- trend\nrising:\n  description: Now falling\n  where: close < close_prev\n\n# --- volume\n"
    assert_equal %w[rising busy], SQA::Screener::Library.new(@path).names
    assert_equal 'volume > 2 * sma_20_volume', saved(:busy).where
  end

  def test_awkward_sql_round_trips
    where = "(close - open) / open > 0.01 AND ticker NOT IN ('x #1: y', 'it''s')"
    screener(where).save(:awkward, description: 'Quotes: and a colon', path: @path)

    assert_equal where, saved(:awkward).where
    assert_equal 'Quotes: and a colon', saved(:awkward).description
  end

  def test_screen_without_a_where_saves
    screener(nil, order: 'roc_1 DESC', limit: 10).save(:gainers, path: @path)

    assert_nil saved(:gainers).where
    assert_equal 'roc_1 DESC', saved(:gainers).order
  end

  def test_bad_names_are_refused
    assert_raises(ArgumentError) { screener.save('two words', path: @path) }
    assert_raises(ArgumentError) { screener.save('key: value', path: @path) }
    refute_path_exists @path
  end

  def test_file_permissions_are_kept
    File.write(@path, EXISTING)
    File.chmod(0o600, @path)
    screener.save(:oversold, path: @path)

    assert_equal 0o600, File.stat(@path).mode & 0o777
  end

  def test_unreadable_file_is_left_alone
    File.write(@path, "- not\n- a mapping\n")

    error = assert_raises(ArgumentError) { screener.save(:oversold, path: @path) }
    assert_match(/not saved, #{Regexp.escape(File.realpath(@path))} would not load/, error.message)
    assert_equal "- not\n- a mapping\n", File.read(@path)
    assert_empty Dir.glob(File.join(@dir, '.*.tmp'))
  end

  def test_save_writes_through_a_symlink
    target = File.join(@dir, 'real.yml')
    File.write(target, EXISTING)
    File.symlink(target, @path)
    screener.save(:oversold, path: @path)

    assert File.symlink?(@path)
    assert_includes File.read(target), 'oversold:'
  end

  def test_to_screen_leaves_out_the_universe
    screen = screener(tickers: ['aapl'], as_of: '2024-01-02').to_screen(:x, description: 'd')

    assert_equal({ name: 'x', description: 'd', where: 'rsi_14 < 30', order: nil, limit: nil, columns: nil }, screen.to_h)
  end
end
