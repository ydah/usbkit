# frozen_string_literal: true

module UsbKit
  module Backend
    ##
    # Abstract backend contract for USB operations.
    #
    class Base
      # @return [Array<Hash>]
      def enumerate_devices
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @return [Object]
      def open_device(device_handle)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @return [void]
      def close_device(device_handle)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param config_value [Integer]
      # @return [void]
      def set_configuration(device_handle, config_value)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param interface_number [Integer]
      # @return [void]
      def claim_interface(device_handle, interface_number)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param interface_number [Integer]
      # @return [void]
      def release_interface(device_handle, interface_number)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param interface_number [Integer]
      # @param alternate_setting [Integer]
      # @return [void]
      def set_alternate_interface(device_handle, interface_number, alternate_setting)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param setup [Hash]
      # @param length [Integer]
      # @return [Hash]
      def control_transfer_in(device_handle, setup, length)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param setup [Hash]
      # @param data [String, nil]
      # @return [Hash]
      def control_transfer_out(device_handle, setup, data)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @param length [Integer]
      # @param timeout [Integer]
      # @return [Hash]
      def bulk_transfer_in(device_handle, endpoint, length, timeout:)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @param data [String]
      # @param timeout [Integer]
      # @return [Hash]
      def bulk_transfer_out(device_handle, endpoint, data, timeout:)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @param packet_lengths [Array<Integer>]
      # @return [Hash]
      def isochronous_transfer_in(device_handle, endpoint, packet_lengths)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @param data [String]
      # @param packet_lengths [Array<Integer>]
      # @return [Hash]
      def isochronous_transfer_out(device_handle, endpoint, data, packet_lengths)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param endpoint [Integer]
      # @return [void]
      def clear_halt(device_handle, endpoint)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @return [void]
      def reset_device(device_handle)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @return [Hash]
      def get_device_descriptor(device_handle)
        raise NotImplementedError
      end

      # @param device_handle [Object]
      # @param index [Integer]
      # @return [Object]
      def get_configuration_descriptor(device_handle, index)
        raise NotImplementedError
      end
    end
  end
end
