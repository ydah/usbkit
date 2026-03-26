# frozen_string_literal: true

module UsbKit
  ##
  # Immutable USB configuration descriptor.
  #
  class Configuration
    # @return [Device, nil] parent device
    # @return [Integer] USB configuration value
    # @return [String, nil] configuration name
    # @return [Array<Interface>] interfaces for the configuration
    attr_reader :device, :configuration_value, :configuration_name, :interfaces

    # @param attrs [Hash]
    # @param device [Device, nil]
    # @return [void]
    def initialize(attrs, device: nil)
      @device = device
      @configuration_value = attrs.fetch(:configuration_value)
      @configuration_name = attrs[:configuration_name]
      @interfaces = Array(attrs.fetch(:interfaces, [])).map { |interface| build_interface(interface) }.freeze
      freeze
    end

    # @return [Hash]
    def to_h
      {
        configuration_value: configuration_value,
        configuration_name: configuration_name,
        interfaces: interfaces.map(&:to_h)
      }
    end

    # @return [String]
    def inspect
      "#<#{self.class} configuration_value=#{configuration_value.inspect} interfaces=#{interfaces.size}>"
    end

    private

    def build_interface(interface)
      interface.is_a?(Interface) ? interface : Interface.new(interface)
    end
  end
end
