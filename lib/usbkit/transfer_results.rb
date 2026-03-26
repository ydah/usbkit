# frozen_string_literal: true

module UsbKit
  module TransferResultValidation
    private

    def validate_status(status)
      return status if TransferStatus.valid?(status)

      raise ArgumentError, "Invalid transfer status: #{status.inspect}"
    end
  end

  ##
  # Result for control and bulk IN transfers.
  #
  class InTransferResult
    include TransferResultValidation

    # @return [String, nil] received data
    # @return [Symbol] transfer status
    attr_reader :data, :status

    # @param attrs [Hash]
    # @return [void]
    def initialize(attrs)
      @data = attrs[:data]
      @status = validate_status(attrs.fetch(:status))
      freeze
    end

    # @return [Hash]
    def to_h
      { data: data, status: status }
    end

    # @return [String]
    def inspect
      "#<#{self.class} status=#{status.inspect} bytes=#{data&.bytesize || 0}>"
    end
  end

  ##
  # Result for control and bulk OUT transfers.
  #
  class OutTransferResult
    include TransferResultValidation

    # @return [Integer] number of bytes written
    # @return [Symbol] transfer status
    attr_reader :bytes_written, :status

    # @param attrs [Hash]
    # @return [void]
    def initialize(attrs)
      @bytes_written = attrs.fetch(:bytes_written)
      @status = validate_status(attrs.fetch(:status))
      freeze
    end

    # @return [Hash]
    def to_h
      { bytes_written: bytes_written, status: status }
    end

    # @return [String]
    def inspect
      "#<#{self.class} status=#{status.inspect} bytes_written=#{bytes_written.inspect}>"
    end
  end

  ##
  # Per-packet result for isochronous IN transfers.
  #
  class IsochronousInTransferPacket
    include TransferResultValidation

    # @return [String, nil] packet payload
    # @return [Symbol] packet status
    attr_reader :data, :status

    # @param attrs [Hash]
    # @return [void]
    def initialize(attrs)
      @data = attrs[:data]
      @status = validate_status(attrs.fetch(:status))
      freeze
    end

    # @return [Hash]
    def to_h
      { data: data, status: status }
    end

    # @return [String]
    def inspect
      "#<#{self.class} status=#{status.inspect} bytes=#{data&.bytesize || 0}>"
    end
  end

  ##
  # Result for isochronous IN transfers.
  #
  class IsochronousInTransferResult
    # @return [String, nil] concatenated transfer data
    # @return [Array<IsochronousInTransferPacket>] packet-level results
    attr_reader :data, :packets

    # @param attrs [Hash]
    # @return [void]
    def initialize(attrs)
      @packets = Array(attrs.fetch(:packets, [])).map { |packet| build_packet(packet) }.freeze
      @data = attrs.key?(:data) ? attrs[:data] : packets.filter_map(&:data).join
      freeze
    end

    # @return [Hash]
    def to_h
      { data: data, packets: packets.map(&:to_h) }
    end

    # @return [String]
    def inspect
      "#<#{self.class} packets=#{packets.size} bytes=#{data&.bytesize || 0}>"
    end

    private

    def build_packet(packet)
      packet.is_a?(IsochronousInTransferPacket) ? packet : IsochronousInTransferPacket.new(packet)
    end
  end

  ##
  # Per-packet result for isochronous OUT transfers.
  #
  class IsochronousOutTransferPacket
    include TransferResultValidation

    # @return [Integer] number of bytes written for the packet
    # @return [Symbol] packet status
    attr_reader :bytes_written, :status

    # @param attrs [Hash]
    # @return [void]
    def initialize(attrs)
      @bytes_written = attrs.fetch(:bytes_written)
      @status = validate_status(attrs.fetch(:status))
      freeze
    end

    # @return [Hash]
    def to_h
      { bytes_written: bytes_written, status: status }
    end

    # @return [String]
    def inspect
      "#<#{self.class} status=#{status.inspect} bytes_written=#{bytes_written.inspect}>"
    end
  end

  ##
  # Result for isochronous OUT transfers.
  #
  class IsochronousOutTransferResult
    # @return [Array<IsochronousOutTransferPacket>] packet-level results
    attr_reader :packets

    # @param attrs [Hash]
    # @return [void]
    def initialize(attrs)
      @packets = Array(attrs.fetch(:packets, [])).map { |packet| build_packet(packet) }.freeze
      freeze
    end

    # @return [Hash]
    def to_h
      { packets: packets.map(&:to_h) }
    end

    # @return [String]
    def inspect
      "#<#{self.class} packets=#{packets.size}>"
    end

    private

    def build_packet(packet)
      packet.is_a?(IsochronousOutTransferPacket) ? packet : IsochronousOutTransferPacket.new(packet)
    end
  end
end
