# frozen_string_literal: true

module UsbKit
  class Endpoint
    attr_reader :endpoint_number, :direction, :type, :packet_size

    def initialize(attrs)
      @endpoint_number = attrs.fetch(:endpoint_number)
      @direction = validate_direction(attrs.fetch(:direction))
      @type = validate_type(attrs.fetch(:type))
      @packet_size = attrs.fetch(:packet_size)
      freeze
    end

    def to_h
      {
        endpoint_number: endpoint_number,
        direction: direction,
        type: type,
        packet_size: packet_size
      }
    end

    def inspect
      "#<#{self.class} #{to_h.map { |key, value| "#{key}=#{value.inspect}" }.join(' ')}>"
    end

    private

    def validate_direction(direction)
      return direction if Direction.valid?(direction)

      raise ArgumentError, "Invalid direction: #{direction.inspect}"
    end

    def validate_type(type)
      return type if EndpointType.valid?(type)

      raise ArgumentError, "Invalid endpoint type: #{type.inspect}"
    end
  end
end
