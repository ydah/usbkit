# frozen_string_literal: true

module UsbKit
  module Backend
    class Base
      def enumerate_devices
        raise NotImplementedError
      end

      def open_device(_device_handle)
        raise NotImplementedError
      end

      def close_device(_device_handle)
        raise NotImplementedError
      end

      def set_configuration(_device_handle, _config_value)
        raise NotImplementedError
      end

      def claim_interface(_device_handle, _interface_number)
        raise NotImplementedError
      end

      def release_interface(_device_handle, _interface_number)
        raise NotImplementedError
      end

      def set_alternate_interface(_device_handle, _interface_number, _alternate_setting)
        raise NotImplementedError
      end

      def control_transfer_in(_device_handle, _setup, _length)
        raise NotImplementedError
      end

      def control_transfer_out(_device_handle, _setup, _data)
        raise NotImplementedError
      end

      def bulk_transfer_in(_device_handle, _endpoint, _length, timeout:)
        raise NotImplementedError
      end

      def bulk_transfer_out(_device_handle, _endpoint, _data, timeout:)
        raise NotImplementedError
      end

      def isochronous_transfer_in(_device_handle, _endpoint, _packet_lengths)
        raise NotImplementedError
      end

      def isochronous_transfer_out(_device_handle, _endpoint, _data, _packet_lengths)
        raise NotImplementedError
      end

      def clear_halt(_device_handle, _endpoint)
        raise NotImplementedError
      end

      def reset_device(_device_handle)
        raise NotImplementedError
      end

      def get_device_descriptor(_device_handle)
        raise NotImplementedError
      end

      def get_configuration_descriptor(_device_handle, _index)
        raise NotImplementedError
      end
    end
  end
end
