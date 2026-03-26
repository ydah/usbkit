# frozen_string_literal: true

module UsbKit
  ##
  # Device connection lifecycle event.
  #
  class ConnectionEvent
    EVENT_TYPES = %i[connect disconnect].freeze

    # @return [Device] related device
    # @return [Symbol] :connect or :disconnect
    attr_reader :device, :type

    # @param attrs [Hash]
    # @raise [ArgumentError] when the event type is unsupported
    # @return [void]
    def initialize(attrs)
      @device = attrs.fetch(:device)
      @type = validate_type(attrs.fetch(:type))
      freeze
    end

    # @return [Hash]
    def to_h
      { device: device, type: type }
    end

    # @return [String]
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
