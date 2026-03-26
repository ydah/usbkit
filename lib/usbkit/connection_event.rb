# frozen_string_literal: true

module UsbKit
  class ConnectionEvent
    EVENT_TYPES = %i[connect disconnect].freeze

    attr_reader :device, :type

    def initialize(attrs)
      @device = attrs.fetch(:device)
      @type = validate_type(attrs.fetch(:type))
      freeze
    end

    def to_h
      { device: device, type: type }
    end

    def inspect
      "#<#{self.class} type=#{type.inspect} device=#{device.inspect}>"
    end

    private

    def validate_type(type)
      return type if EVENT_TYPES.include?(type)

      raise ArgumentError, "Invalid event type: #{type.inspect}"
    end
  end
end
