# frozen_string_literal: true

module UsbKit
  module TransferResultValidation
    private

    def validate_status(status)
      return status if TransferStatus.valid?(status)

      raise ArgumentError, "Invalid transfer status: #{status.inspect}"
    end
  end

  class InTransferResult
    include TransferResultValidation

    attr_reader :data, :status

    def initialize(attrs)
      @data = attrs[:data]
      @status = validate_status(attrs.fetch(:status))
      freeze
    end

    def to_h
      { data: data, status: status }
    end

    def inspect
      "#<#{self.class} status=#{status.inspect} bytes=#{data&.bytesize || 0}>"
    end
  end

  class OutTransferResult
    include TransferResultValidation

    attr_reader :bytes_written, :status

    def initialize(attrs)
      @bytes_written = attrs.fetch(:bytes_written)
      @status = validate_status(attrs.fetch(:status))
      freeze
    end

    def to_h
      { bytes_written: bytes_written, status: status }
    end

    def inspect
      "#<#{self.class} status=#{status.inspect} bytes_written=#{bytes_written.inspect}>"
    end
  end

  class IsochronousInTransferPacket
    include TransferResultValidation

    attr_reader :data, :status

    def initialize(attrs)
      @data = attrs[:data]
      @status = validate_status(attrs.fetch(:status))
      freeze
    end

    def to_h
      { data: data, status: status }
    end

    def inspect
      "#<#{self.class} status=#{status.inspect} bytes=#{data&.bytesize || 0}>"
    end
  end

  class IsochronousInTransferResult
    attr_reader :data, :packets

    def initialize(attrs)
      @packets = Array(attrs.fetch(:packets, [])).map { |packet| build_packet(packet) }.freeze
      @data = attrs.key?(:data) ? attrs[:data] : packets.filter_map(&:data).join
      freeze
    end

    def to_h
      { data: data, packets: packets.map(&:to_h) }
    end

    def inspect
      "#<#{self.class} packets=#{packets.size} bytes=#{data&.bytesize || 0}>"
    end

    private

    def build_packet(packet)
      packet.is_a?(IsochronousInTransferPacket) ? packet : IsochronousInTransferPacket.new(packet)
    end
  end

  class IsochronousOutTransferPacket
    include TransferResultValidation

    attr_reader :bytes_written, :status

    def initialize(attrs)
      @bytes_written = attrs.fetch(:bytes_written)
      @status = validate_status(attrs.fetch(:status))
      freeze
    end

    def to_h
      { bytes_written: bytes_written, status: status }
    end

    def inspect
      "#<#{self.class} status=#{status.inspect} bytes_written=#{bytes_written.inspect}>"
    end
  end

  class IsochronousOutTransferResult
    attr_reader :packets

    def initialize(attrs)
      @packets = Array(attrs.fetch(:packets, [])).map { |packet| build_packet(packet) }.freeze
      freeze
    end

    def to_h
      { packets: packets.map(&:to_h) }
    end

    def inspect
      "#<#{self.class} packets=#{packets.size}>"
    end

    private

    def build_packet(packet)
      packet.is_a?(IsochronousOutTransferPacket) ? packet : IsochronousOutTransferPacket.new(packet)
    end
  end
end
