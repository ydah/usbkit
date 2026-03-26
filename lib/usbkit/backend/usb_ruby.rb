# frozen_string_literal: true

begin
  require "usb"
rescue LoadError
  nil
end

require_relative "base"

module UsbKit
  module Backend
    class UsbRuby < Base
    end
  end
end

require_relative "usb_ruby/device_wrapper"

module UsbKit
  module Backend
    ##
    # usb-ruby backed implementation of the UsbKit backend contract.
    #
    class UsbRuby
      REQUEST_TYPE_BITS = {
        standard: 0x00,
        class: 0x20,
        vendor: 0x40
      }.freeze

      RECIPIENT_BITS = {
        device: 0x00,
        interface: 0x01,
        endpoint: 0x02,
        other: 0x03
      }.freeze

      # @param usb_context [Object, nil]
      # @param mutex [Mutex]
      # @raise [BackendNotAvailableError] when usb-ruby is not available
      # @return [void]
      def initialize(usb_context: nil, mutex: Mutex.new)
        raise BackendNotAvailableError, "usb-ruby backend not available" unless defined?(USB::Context)

        @mutex = mutex
        @usb_context = usb_context || USB::Context.new
      end

      # @return [void]
      def finalize
        synchronize do
          @usb_context&.close if @usb_context.respond_to?(:close)
        end
      end

      # @return [Array<Hash>]
      def enumerate_devices
        synchronize do
          Array(@usb_context.devices).map { |usb_device| DeviceWrapper.new(usb_device).to_h }
        end
      rescue StandardError => error
        raise map_error(error)
      end

      # @param raw_device [Object]
      # @return [Object]
      def open_device(raw_device)
        synchronize { raw_device.open }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @return [void]
      def close_device(device_handle)
        synchronize { device_handle.close }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param config_value [Integer]
      # @return [void]
      def set_configuration(device_handle, config_value)
        synchronize { device_handle.set_configuration(config_value) }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param interface_number [Integer]
      # @return [void]
      def claim_interface(device_handle, interface_number)
        synchronize { device_handle.claim_interface(interface_number) }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param interface_number [Integer]
      # @return [void]
      def release_interface(device_handle, interface_number)
        synchronize { device_handle.release_interface(interface_number) }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param interface_number [Integer]
      # @param alternate_setting [Integer]
      # @return [void]
      def set_alternate_interface(device_handle, interface_number, alternate_setting)
        synchronize { device_handle.set_interface_alt_setting(interface_number, alternate_setting) }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param setup [Hash]
      # @param length [Integer]
      # @return [Hash]
      def control_transfer_in(device_handle, setup, length)
        response = synchronize do
          device_handle.control_transfer(
            bmRequestType: build_request_type(setup, :in),
            bRequest: setup[:request],
            wValue: setup[:value],
            wIndex: setup[:index],
            dataIn: length
          )
        end

        { status: TransferStatus::OK, data: response }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param setup [Hash]
      # @param data [String, nil]
      # @return [Hash]
      def control_transfer_out(device_handle, setup, data)
        bytes_written = synchronize do
          params = {
            bmRequestType: build_request_type(setup, :out),
            bRequest: setup[:request],
            wValue: setup[:value],
            wIndex: setup[:index]
          }
          params[:dataOut] = data if data
          device_handle.control_transfer(**params)
        end

        { status: TransferStatus::OK, bytes_written: bytes_written || data&.bytesize.to_i }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @param length [Integer]
      # @param timeout [Integer]
      # @return [Hash]
      def bulk_transfer_in(device_handle, endpoint, length, timeout:)
        data = synchronize do
          device_handle.bulk_transfer(
            endpoint: endpoint | 0x80,
            dataIn: length,
            timeout: timeout
          )
        end

        { status: TransferStatus::OK, data: data }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @param data [String]
      # @param timeout [Integer]
      # @return [Hash]
      def bulk_transfer_out(device_handle, endpoint, data, timeout:)
        bytes_written = synchronize do
          device_handle.bulk_transfer(
            endpoint: endpoint,
            dataOut: data,
            timeout: timeout
          )
        end

        { status: TransferStatus::OK, bytes_written: bytes_written || data.bytesize }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @param packet_lengths [Array<Integer>]
      # @raise [NotImplementedError] when usb-ruby has no isochronous support
      # @return [Hash]
      def isochronous_transfer_in(device_handle, endpoint, packet_lengths)
        raise NotImplementedError, "isochronous transfers require usb-ruby isochronous support" unless device_handle.respond_to?(:isochronous_transfer)

        transfer = synchronize do
          device_handle.isochronous_transfer(endpoint: endpoint | 0x80, packet_lengths: packet_lengths)
        end

        {
          data: transfer[:data],
          packets: Array(transfer[:packets]).map { |packet| packet.merge(status: packet.fetch(:status, TransferStatus::OK)) }
        }
      rescue NotImplementedError
        raise
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @param data [String]
      # @param packet_lengths [Array<Integer>]
      # @raise [NotImplementedError] when usb-ruby has no isochronous support
      # @return [Hash]
      def isochronous_transfer_out(device_handle, endpoint, data, packet_lengths)
        raise NotImplementedError, "isochronous transfers require usb-ruby isochronous support" unless device_handle.respond_to?(:isochronous_transfer)

        transfer = synchronize do
          device_handle.isochronous_transfer(
            endpoint: endpoint,
            dataOut: data,
            packet_lengths: packet_lengths
          )
        end

        {
          packets: Array(transfer[:packets]).map do |packet|
            packet.merge(status: packet.fetch(:status, TransferStatus::OK))
          end
        }
      rescue NotImplementedError
        raise
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @return [void]
      def clear_halt(device_handle, endpoint)
        synchronize { device_handle.clear_halt(endpoint) }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param device_handle [Object]
      # @return [void]
      def reset_device(device_handle)
        synchronize { device_handle.reset_device }
      rescue StandardError => error
        raise map_error(error)
      end

      # @param raw_device [Object]
      # @return [Hash]
      def get_device_descriptor(raw_device)
        DeviceWrapper.new(raw_device).to_h
      rescue StandardError => error
        raise map_error(error)
      end

      # @param raw_device [Object]
      # @param index [Integer]
      # @return [Object]
      def get_configuration_descriptor(raw_device, index)
        synchronize do
          if raw_device.respond_to?(:config_descriptor)
            raw_device.config_descriptor(index)
          else
            Array(raw_device.configurations).fetch(index)
          end
        end
      rescue StandardError => error
        raise map_error(error)
      end

      private

      def synchronize(&block)
        @mutex.synchronize(&block)
      end

      def build_request_type(setup, direction)
        direction_bit = direction == :in ? 0x80 : 0x00
        direction_bit | REQUEST_TYPE_BITS.fetch(setup[:request_type]) | RECIPIENT_BITS.fetch(setup[:recipient])
      end

      def map_error(error)
        return error if error.is_a?(UsbKit::Error)

        message = error.message.to_s
        lowered = message.downcase

        return TimeoutError.new(message) if lowered.include?("timeout")
        return DeviceBusyError.new(message) if lowered.include?("busy")
        return DeviceAccessError.new(message) if lowered.include?("access") || lowered.include?("permission")
        return DeviceNotFoundError.new(message) if lowered.include?("not found")
        return TransferError.new(message, status: :stall) if lowered.include?("stall")
        return TransferError.new(message, status: :babble) if lowered.include?("babble")

        Error.new(message.empty? ? error.class.name : message)
      end
    end
  end
end
