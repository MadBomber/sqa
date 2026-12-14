# test/data_frame/table_test.rb
# frozen_string_literal: true

require_relative '../test_helper'
require 'stringio'
require 'tempfile'

class DataFrameTableTest < Minitest::Test
  Table  = SQA::DataFrame::Table
  Series = SQA::DataFrame::Series

  def setup
    @table = Table.new('timestamp' => %w[2024-01-03 2024-01-01 2024-01-02], 'close' => [3.0, 1.0, 2.0])
  end

  def test_builds_from_columns_rows_a_table_or_nothing
    from_rows = Table.new([{ timestamp: '2024-01-03', close: 3.0 }, { 'timestamp' => '2024-01-01', 'close' => 1.0 }])

    assert_equal %w[timestamp close], from_rows.columns
    assert_equal [3.0, 1.0], from_rows['close'].to_a
    assert_equal @table, Table.new(@table)
    assert_equal [0, 0], Table.new.shape
    assert_equal [0, 0], Table.new([]).shape
    assert_empty Table.new({})
  end

  def test_rows_missing_a_key_are_filled_with_nil
    table = Table.new([{ 'a' => 1 }, { 'a' => 2, 'b' => 3 }])

    assert_equal [nil, 3], table['b'].to_a
  end

  def test_rejects_ragged_columns_and_unknown_sources
    assert_raises(ArgumentError) { Table.new('a' => [1, 2], 'b' => [1]) }
    assert_raises(ArgumentError) { Table.new('not a table') }
  end

  def test_shape_and_column_access
    assert_equal [3, 2], @table.shape
    assert_equal 3, @table.height
    assert_equal 2, @table.width
    assert_equal [3.0, 1.0, 2.0], @table[:close].to_a
    assert_match(/no column named "nope"/, assert_raises(KeyError) { @table['nope'] }.message)
  end

  def test_is_immutable_and_hands_out_copies
    @table['close'].to_a << 99.0
    @table.to_h['close'] << 99.0

    assert_equal [3.0, 1.0, 2.0], @table['close'].to_a
  end

  def test_rows_named_and_bare
    assert_equal ['2024-01-03', 3.0], @table.rows.first
    assert_equal({ 'timestamp' => '2024-01-03', 'close' => 3.0 }, @table.rows(named: true).first)
    assert_empty Table.new.rows(named: true)
  end

  def test_with_columns_adds_and_replaces
    table = @table.with_columns(@table['close'].alias('adj'), Series.new('close', [0, 0, 0]))

    assert_equal %w[timestamp close adj], table.columns
    assert_equal [3.0, 1.0, 2.0], table['adj'].to_a
    assert_equal [0, 0, 0], table['close'].to_a
  end

  def test_rename_leaves_unmapped_columns_alone
    assert_equal %w[timestamp price], @table.rename(close: 'price').columns
  end

  def test_vstack_appends_rows_and_requires_matching_columns
    stacked = @table.vstack(Table.new('close' => [4.0], 'timestamp' => ['2024-01-04']))

    assert_equal 4, stacked.height
    assert_equal 4.0, stacked['close'].last
    assert_raises(ArgumentError) { @table.vstack(Table.new('other' => [1])) }
  end

  def test_filter_keeps_matching_rows
    assert_equal %w[2024-01-03 2024-01-02], @table.filter { |row| row['timestamp'] > '2024-01-01' }['timestamp'].to_a
  end

  def test_sort_is_stable_and_puts_nils_last
    assert_equal [1.0, 2.0, 3.0], @table.sort('timestamp')['close'].to_a
    assert_equal [3.0, 2.0, 1.0], @table.sort('timestamp', descending: true)['close'].to_a

    table = Table.new('k' => [2, nil, 1, 2], 'v' => %w[a b c d])

    assert_equal %w[c a d b], table.sort('k')['v'].to_a
    assert_raises(KeyError) { @table.sort('nope') }
  end

  def test_unique_keeps_the_first_or_last_occurrence_in_row_order
    table = Table.new('k' => [1, 2, 1, 3], 'v' => %w[a b c d])

    assert_equal %w[a b d], table.unique(subset: ['k'])['v'].to_a
    assert_equal %w[b c d], table.unique(subset: 'k', keep: 'last')['v'].to_a
    assert_equal 4, table.unique.height
  end

  def test_head_and_tail
    assert_equal [3.0, 1.0], @table.head(2)['close'].to_a
    assert_equal [2.0], @table.tail(1)['close'].to_a
  end

  def test_csv_round_trip
    Tempfile.create(['table', '.csv']) do |file|
      @table.write_csv(file.path)

      assert_equal @table, Table.read_csv(file.path)
    end
  end

  def test_read_csv_infers_types_and_honours_overrides
    csv   = "date,open,volume,note,code\n2024-01-02,10,1.5e3,,007x\n2024-01-03,10.5,2000,hi,8\n"
    table = Table.read_csv(StringIO.new(csv), types: { 'open' => Float, 'volume' => Integer })

    assert_equal %w[2024-01-02 2024-01-03], table['date'].to_a
    assert_equal [10.0, 10.5], table['open'].to_a
    assert_equal [1500, 2000], table['volume'].to_a
    assert_equal [nil, 'hi'], table['note'].to_a
    assert_equal ['007x', 8], table['code'].to_a
  end

  def test_cast_and_infer
    assert_nil Table.cast('  ')
    assert_equal '12', Table.cast('12', String)
    assert_equal(-3, Table.infer('-3'))
    assert_in_delta 0.5, Table.infer('.5')
    assert_equal 'AAPL', Table.infer('AAPL')
  end

  def test_series_behaves_like_a_read_only_column
    series = Series.new(:close, [1.0, nil, 3.0])

    assert_equal 'close', series.name
    assert_equal 3, series.size
    assert_equal [1.0, 3.0], series.compact
    assert_in_delta 2.0, series.mean
    assert_nil Series.new('empty', []).mean
    assert_equal [3.0], series.last(1)
    assert_equal [2.0, nil, 6.0], series.map_elements { |v| v && (v * 2) }.to_a
    assert_equal 'adj', series.alias('adj').name
    assert_equal series, Series.new('close', [1.0, nil, 3.0])
    assert_predicate Series.new('empty', []), :empty?
  end
end
