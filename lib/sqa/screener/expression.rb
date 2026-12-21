# lib/sqa/screener/expression.rb
# frozen_string_literal: true

module SQA
  class Screener
    # Finds the column names an SQL fragment refers to.
    #
    # A screen's condition and ordering are SQLite expressions over one row
    # per ticker. Every bare identifier in them names a column the screener
    # must compute, except SQL keywords and function names: a name followed
    # by "(" is a call, so `max(close, open)` stays SQLite's MAX while a bare
    # `max_252` is TA-Lib's. Text inside single quotes is a string literal
    # and is skipped.
    module Expression
      # Words SQLite gives meaning to inside an expression.
      KEYWORDS = %w[
        and or not in is null like glob regexp match between case when then
        else end asc desc nulls first last true false escape collate nocase
        binary rtrim cast as integer real text numeric blob exists distinct
        current_date current_time current_timestamp
      ].to_set.freeze

      # An identifier not followed by an opening parenthesis.
      IDENTIFIER = /\b([A-Za-z_][A-Za-z0-9_]*)\b(?!\s*\()/

      # A single-quoted SQL string literal ('' escapes a quote).
      STRING_LITERAL = /'(?:[^']|'')*'/

      module_function

      # @param sql [String, nil] an SQL expression fragment
      # @return [Array<String>] the lowercase column names it uses, in order
      #   of first appearance
      def names(sql)
        return [] if sql.nil?

        identifiers = sql.gsub(STRING_LITERAL, "''").scan(IDENTIFIER).flatten.map(&:downcase)
        identifiers.reject { KEYWORDS.include?(it) }.uniq
      end
    end
  end
end
