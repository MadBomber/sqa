# lib/sqa/screener/library.rb
# frozen_string_literal: true

require 'yaml'

module SQA
  class Screener
    # One saved screen: a name, what it looks for, and the screener keywords
    # that find it.
    Screen = Data.define(:name, :description, :where, :order, :limit, :columns)

    class Screen
      # @param overrides [Hash] screener keywords that replace the saved ones
      #   (where:, order:, limit:, columns:) or choose the universe (tickers:,
      #   as_of:, bars:, stale:, store:)
      # @return [Screener] a screener for this screen, not yet run
      def screener(**overrides)
        saved = { order:, limit:, columns: columns || [] }.compact
        Screener.new(overrides.fetch(:where, where), **saved, **overrides.except(:where))
      end
    end

    # The named screens saved in a YAML file, `screens.yml` in SQA's XDG
    # config directory by default. Each top-level key names a screen; its
    # value holds a description and the screener's keywords:
    #
    #   golden_cross:
    #     description: 50-day SMA crossed above the 200-day SMA today
    #     where: sma_50_prev <= sma_200_prev AND sma_50 > sma_200
    #     order: sma_50 / sma_200 DESC
    #     limit: 20
    #     columns: rsi_14 volume
    class Library
      FILENAME = 'screens.yml'

      # The keys a screen may have.
      KEYS = %w[description where order limit columns].freeze

      # @return [Pathname] the file the screens were read from
      attr_reader :path

      # @return [Hash{String => Screen}] the screens, by name
      attr_reader :screens

      # The screens file SQA is configured to use: `SQA.config.screens_file`
      # (the SQA_SCREENS_FILE environment variable, or `screens_file:` in
      # sqa.yml) when set; otherwise `$XDG_CONFIG_HOME/sqa/screens.yml` when
      # XDG_CONFIG_HOME is set, else `~/.config/sqa/screens.yml`: where SQA's
      # own `sqa.yml` is looked for.
      #
      # @param env [Hash] the environment to read XDG_CONFIG_HOME from
      # @param configured [String, nil] the configured screens file
      # @return [Pathname]
      def self.default_path(env = ENV, configured: SQA.config&.screens_file)
        return Pathname.new(configured.to_s).expand_path unless configured.to_s.empty?

        home = env['XDG_CONFIG_HOME'].to_s
        base = home.empty? ? File.join(Dir.home, '.config') : home
        Pathname.new(base).join('sqa', FILENAME)
      end

      # @param path [String, Pathname] the YAML file
      # @raise [ArgumentError] when the file is missing, is not a mapping of
      #   names to screens, or a screen has a key not in {KEYS}
      def initialize(path = self.class.default_path)
        @path = Pathname.new(path.to_s).expand_path
        raise ArgumentError, "no screens file at #{@path}" unless @path.file?

        document = parse
        raise ArgumentError, "#{@path} must map screen names to screens" unless document.is_a?(Hash)

        @screens = document.to_h { |name, fields| [name.to_s, build(name.to_s, fields)] }
      end

      # @return [Array<String>] the screen names, in file order
      def names = screens.keys

      # @param name [String, Symbol]
      # @return [Screen]
      # @raise [KeyError] when there is no screen by that name
      def fetch(name)
        screens.fetch(name.to_s) do
          raise KeyError, "no screen named #{name} in #{path} (have: #{names.join(', ')})"
        end
      end

      private

      # The file's YAML document, or an empty mapping for an empty file.
      def parse
        YAML.safe_load_file(@path) || {}
      rescue Psych::SyntaxError => e
        raise ArgumentError, "#{@path} is not valid YAML: #{e.problem} at line #{e.line}"
      end

      def build(name, fields)
        raise ArgumentError, "screen #{name} in #{path} must be a mapping" unless fields.is_a?(Hash)

        unknown = fields.keys.map(&:to_s) - KEYS
        raise ArgumentError, "screen #{name} has unknown keys: #{unknown.join(', ')}" unless unknown.empty?

        Screen.new(name:, **KEYS.to_h { |key| [key.to_sym, fields[key]] })
      end
    end
  end
end
