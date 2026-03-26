# frozen_string_literal: true

require_relative "base"

module UsbKit
  module Backend
    class Usbfs < Base
    end
  end
end

require_relative "usbfs/ioctl_commands"
require_relative "usbfs/sysfs_reader"

module UsbKit
  module Backend
    ##
    # Linux usbfs fallback backend.
    #
    class Usbfs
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

      # @param sysfs_reader [SysfsReader]
      # @param file_class [Class]
      # @param linux [Boolean]
      # @raise [BackendNotAvailableError] unless running on Linux
      # @return [void]
      def initialize(sysfs_reader: SysfsReader.new, file_class: File, linux: RUBY_PLATFORM.match?(/linux/i))
        raise BackendNotAvailableError, "usbfs backend is only available on Linux" unless linux

        @sysfs_reader = sysfs_reader
        @file_class = file_class
      end

      # @return [Array<Hash>]
      def enumerate_devices
        @sysfs_reader.enumerate
      end

      # @param raw_device [Hash, String]
      # @raise [DeviceAccessError, DeviceNotFoundError]
      # @return [File]
      def open_device(raw_device)
        path = raw_device.is_a?(Hash) ? raw_device[:dev_path] : raw_device
        raise DeviceNotFoundError, "usbfs device path is unavailable" unless path

        @file_class.open(path, "rb+")
      rescue Errno::EACCES => error
        raise DeviceAccessError, error.message
      rescue Errno::ENOENT => error
        raise DeviceNotFoundError, error.message
      end

      # @param device_handle [File]
      # @return [void]
      def close_device(device_handle)
        device_handle.close
      end

      # @param device_handle [File]
      # @param config_value [Integer]
      # @return [Integer]
      def set_configuration(device_handle, config_value)
        device_handle.ioctl(self.class::USBDEVFS_SETCONFIG, [config_value].pack("I"))
      end

      # @param device_handle [File]
      # @param interface_number [Integer]
      # @return [Integer]
      def claim_interface(device_handle, interface_number)
        device_handle.ioctl(self.class::USBDEVFS_CLAIMINTF, [interface_number].pack("I"))
      end

      # @param device_handle [File]
      # @param interface_number [Integer]
      # @return [Integer]
      def release_interface(device_handle, interface_number)
        device_handle.ioctl(self.class::USBDEVFS_RELEASEINTF, [interface_number].pack("I"))
      end

      # @param device_handle [File]
      # @param interface_number [Integer]
      # @param alternate_setting [Integer]
      # @return [Integer]
      def set_alternate_interface(device_handle, interface_number, alternate_setting)
        payload = [interface_number, alternate_setting].pack("II")
        device_handle.ioctl(self.class::USBDEVFS_SETINTF, payload)
      end

      # @param device_handle [File]
      # @param setup [Hash]
      # @param length [Integer]
      # @return [Hash]
      def control_transfer_in(device_handle, setup, length)
        payload = build_control_payload(setup, :in, length: length)
        device_handle.ioctl(self.class::USBDEVFS_CONTROL, payload)
        { status: TransferStatus::OK, data: device_handle.read(length) }
      end

      # @param device_handle [File]
      # @param setup [Hash]
      # @param data [String, nil]
      # @return [Hash]
      def control_transfer_out(device_handle, setup, data)
        payload = build_control_payload(setup, :out, data: data.to_s)
        device_handle.ioctl(self.class::USBDEVFS_CONTROL, payload)
        { status: TransferStatus::OK, bytes_written: data.to_s.bytesize }
      end

      # @param device_handle [File]
      # @param endpoint [Integer]
      # @param length [Integer]
      # @param timeout [Integer]
      # @return [Hash]
      def bulk_transfer_in(device_handle, endpoint, length, timeout:)
        payload = [endpoint | 0x80, length, timeout].pack("III")
        device_handle.ioctl(self.class::USBDEVFS_BULK, payload)
        { status: TransferStatus::OK, data: device_handle.read(length) }
      end

      # @param device_handle [File]
      # @param endpoint [Integer]
      # @param data [String]
      # @param timeout [Integer]
      # @return [Hash]
      def bulk_transfer_out(device_handle, endpoint, data, timeout:)
        payload = [endpoint, data.bytesize, timeout].pack("III") + data
        device_handle.ioctl(self.class::USBDEVFS_BULK, payload)
        { status: TransferStatus::OK, bytes_written: data.bytesize }
      end

      # @raise [NotImplementedError]
      # @return [void]
      def isochronous_transfer_in(_device_handle, _endpoint, _packet_lengths)
        raise NotImplementedError, "usbfs isochronous transfers are not implemented"
      end

      # @raise [NotImplementedError]
      # @return [void]
      def isochronous_transfer_out(_device_handle, _endpoint, _data, _packet_lengths)
        raise NotImplementedError, "usbfs isochronous transfers are not implemented"
      end

      # @param device_handle [File]
      # @param endpoint [Integer]
      # @return [Integer]
      def clear_halt(device_handle, endpoint)
        device_handle.ioctl(self.class::USBDEVFS_CLEAR_HALT, [endpoint].pack("I"))
      end

      # @param device_handle [File]
      # @return [Integer]
      def reset_device(device_handle)
        device_handle.ioctl(self.class::USBDEVFS_RESET, "".b)
      end

      # @param device_handle [Object]
      # @return [Object]
      def get_device_descriptor(device_handle)
        device_handle
      end

      # @raise [NotImplementedError]
      # @return [void]
      def get_configuration_descriptor(_device_handle, _index)
        raise NotImplementedError, "usbfs configuration descriptors are not implemented"
      end

      private

      def build_control_payload(setup, direction, length: 0, data: "".b)
        [
          build_request_type(setup, direction),
          setup[:request],
          setup[:value],
          setup[:index],
          data.bytesize,
          UsbKit.config.transfer_timeout,
          length
        ].pack("CCSSIII") + data
      end

      def build_request_type(setup, direction)
        direction_bit = direction == :in ? 0x80 : 0x00
        direction_bit | REQUEST_TYPE_BITS.fetch(setup[:request_type]) | RECIPIENT_BITS.fetch(setup[:recipient])
      end
    end
  end
end
