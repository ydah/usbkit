# frozen_string_literal: true

module UsbKit
  class Configuration
    attr_reader :device, :configuration_value, :configuration_name, :interfaces

    def initialize(attrs, device: nil)
      @device = device
      @configuration_value = attrs.fetch(:configuration_value)
      @configuration_name = attrs[:configuration_name]
      @interfaces = Array(attrs.fetch(:interfaces, [])).map { |interface| build_interface(interface) }.freeze
      freeze
    end

    def to_h
      {
        configuration_value: configuration_value,
        configuration_name: configuration_name,
        interfaces: interfaces.map(&:to_h)
      }
    end

    def inspect
      "#<#{self.class} configuration_value=#{configuration_value.inspect} interfaces=#{interfaces.size}>"
    end

    private

    def build_interface(interface)
      interface.is_a?(Interface) ? interface : Interface.new(interface)
    end
  end
end
