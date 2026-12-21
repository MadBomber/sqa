# lib/sqa/screener/screens_file.rb
# frozen_string_literal: true

require 'yaml'

module SQA
  class Screener
    # Writes named screens into a screens file without disturbing the rest of
    # it. A screens file is edited by hand, comments and all, so it is never
    # loaded and dumped back: a new screen is added as text at the end, and a
    # replaced one swaps only its own lines (the screen's name and the
    # indented lines under it). The result is checked by loading it as a
    # {Library} before it replaces the file.
    class ScreensFile
      # What a saved screen's name may be.
      NAME = /\A[A-Za-z0-9_-]+\z/

      # @return [Pathname] the screens file
      attr_reader :path

      # @param path [String, Pathname] the screens file; it need not exist yet
      def initialize(path)
        @path = self.class.resolve(path)
      end

      # @param path [String, Pathname]
      # @return [Pathname] the path expanded, and through any symlink when it
      #   exists, so a save replaces the file the link points at
      def self.resolve(path)
        expanded = Pathname.new(path.to_s).expand_path
        expanded.exist? ? expanded.realpath : expanded
      end

      # @param screen [Screen]
      # @param replace [Boolean] replace a screen already saved under its name
      # @return [Pathname] the file written
      # @raise [ArgumentError] when the name is not a plain name, is taken and
      #   replace is false, or the result would not load as a screens file
      def save(screen, replace: false)
        name  = checked_name(screen)
        lines = path.file? ? path.read.lines : []
        start = lines.index { it.match?(/\A#{name}:[ \t]*(#.*)?$/) }
        raise ArgumentError, "a screen named #{name} is already in #{path}; pass replace: true to replace it" if start && !replace

        write(start ? replaced(lines, start, entry(screen)) : appended(lines, entry(screen)), name)
      end

      # @param screen [Screen]
      # @return [String] the screen as YAML text: its name, then its keys indented
      def entry(screen)
        fields = { 'description' => screen.description, 'where' => screen.where, 'order' => screen.order,
                   'limit' => screen.limit, 'columns' => screen.columns }.compact
        { screen.name => fields }.to_yaml(line_width: -1).delete_prefix("---\n")
      end

      private

      # The screen's name, when it is one a screens file can hold as a plain key.
      def checked_name(screen)
        name = screen.name
        return name if NAME.match?(name)

        raise ArgumentError, "a screen name is letters, digits, _ and - only, not #{name.inspect}"
      end

      # The lines with the screen at `start` (its name line and the indented
      # lines under it) swapped for `text`.
      def replaced(lines, start, text)
        stop = start + 1
        stop += 1 while lines[stop]&.match?(/\A[ \t]+\S/)
        (lines[...start] + [text] + lines[stop..]).join
      end

      # The lines with `text` added after a blank line.
      def appended(lines, text)
        return text if lines.empty?

        body = lines.join
        body << "\n" unless body.end_with?("\n")
        "#{body}\n#{text}"
      end

      # Writes `text` beside the file, checks it loads with the screen in it,
      # then moves it into place.
      def write(text, name)
        temp = staged(text)
        Library.new(temp).fetch(name)
        File.rename(temp, path)
        path
      rescue ArgumentError, KeyError => e
        raise ArgumentError, "not saved, #{path} would not load: #{e.message.sub(temp.to_s, path.to_s)}"
      ensure
        temp&.delete if temp&.exist?
      end

      # Writes `text` to a temporary file beside the screens file (creating
      # their directory), with the screens file's permissions when it exists.
      #
      # @return [Pathname] the temporary file
      def staged(text)
        dir = path.dirname
        dir.mkpath
        temp = dir.join(".#{path.basename}.#{Process.pid}.tmp")
        temp.write(text)
        temp.chmod(path.stat.mode) if path.file?
        temp
      end
    end
  end
end
