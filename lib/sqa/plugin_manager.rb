# lib/sqa/plugin_manager.rb

# This class gives plug-in commands a way
# to extend the SQA::Config class propertities.

module SQA
  class PluginManager
    class << self
      attr_writer :registered_properties

      # @return [Hash{Symbol => Hash}] property name to its options
      def registered_properties = @registered_properties ||= {}

      # name (Symbol)

      def new_property(name, options = {})
        registered_properties[name.to_sym] = options
      end
    end
  end
end
