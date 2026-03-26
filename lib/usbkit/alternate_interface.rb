# frozen_string_literal: true

module UsbKit
  class AlternateInterface
    attr_reader :alternate_setting,
                :interface_class,
                :interface_subclass,
                :interface_protocol,
                :interface_name,
                :endpoints

    def initialize(attrs)
      @alternate_setting = attrs.fetch(:alternate_setting)
      @interface_class = attrs.fetch(:interface_class)
      @interface_subclass = attrs.fetch(:interface_subclass)
      @interface_protocol = attrs.fetch(:interface_protocol)
      @interface_name = attrs[:interface_name]
      @endpoints = Array(attrs.fetch(:endpoints, [])).map { |endpoint| build_endpoint(endpoint) }.freeze
      freeze
    end

    def to_h
      {
        alternate_setting: alternate_setting,
        interface_class: interface_class,
        interface_subclass: interface_subclass,
        interface_protocol: interface_protocol,
        interface_name: interface_name,
        endpoints: endpoints.map(&:to_h)
      }
    end

    def inspect
      "#<#{self.class} alternate_setting=#{alternate_setting.inspect} endpoints=#{endpoints.size}>"
    end

    private

    def build_endpoint(endpoint)
      endpoint.is_a?(Endpoint) ? endpoint : Endpoint.new(endpoint)
    end
  end
end
