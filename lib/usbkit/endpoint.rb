# frozen_string_literal: true

module UsbKit
  ##
  # Immutable USB endpoint descriptor.
  #
  class Endpoint
    # @return [Integer] endpoint number without direction bit
    # @return [Symbol] transfer direction
    # @return [Symbol] endpoint type
    # @return [Integer] packet size in bytes
    attr_reader :endpoint_number, :direction, :type, :packet_size

    # @param attrs [Hash]
    # @raise [ArgumentError] when direction or type is invalid
    # @return [void]
    def initialize(attrs)
      @endpoint_number = attrs.fetch(:endpoint_number)
      @direction = validate_direction(attrs.fetch(:direction))
      @type = validate_type(attrs.fetch(:type))
      @packet_size = attrs.fetch(:packet_size)
      freeze
    end

    # @return [Hash]
    def to_h
      {
        endpoint_number: endpoint_number,
        direction: direction,
        type: type,
        packet_size: packet_size
      }
    end

    # @return [String]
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
