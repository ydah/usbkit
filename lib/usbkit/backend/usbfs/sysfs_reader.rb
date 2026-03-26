# frozen_string_literal: true

module UsbKit
  module Backend
    class Usbfs
      ##
      # Reads USB device metadata from Linux sysfs.
      #
      class SysfsReader
        SYSFS_PATH = "/sys/bus/usb/devices"

        # @param sysfs_path [String]
        # @return [void]
        def initialize(sysfs_path: SYSFS_PATH)
          @sysfs_path = sysfs_path
        end

        # @return [Array<Hash>]
        def enumerate
          Dir.glob(File.join(@sysfs_path, "[0-9]*-[0-9]*")).filter_map do |path|
            next unless File.exist?(File.join(path, "idVendor"))

            read_device_info(path)
          end
        end

        private

        def read_device_info(path)
          {
            raw_device: {
              sysfs_path: path,
              dev_path: derive_dev_path(path)
            },
            vendor_id: read_hex(path, "idVendor"),
            product_id: read_hex(path, "idProduct"),
            device_class: read_hex(path, "bDeviceClass"),
            device_subclass: read_hex(path, "bDeviceSubClass"),
            device_protocol: read_hex(path, "bDeviceProtocol"),
            device_version_major: bcd_major(read_hex(path, "bcdDevice")),
            device_version_minor: bcd_minor(read_hex(path, "bcdDevice")),
            device_version_subminor: bcd_subminor(read_hex(path, "bcdDevice")),
            usb_version_major: bcd_major(read_hex(path, "version")),
            usb_version_minor: bcd_minor(read_hex(path, "version")),
            usb_version_subminor: bcd_subminor(read_hex(path, "version")),
            manufacturer_name: read_string(path, "manufacturer"),
            product_name: read_string(path, "product"),
            serial_number: read_string(path, "serial"),
            configurations: [],
            configuration_value: nil,
            bus_number: read_decimal(path, "busnum"),
            device_address: read_decimal(path, "devnum")
          }
        end

        def derive_dev_path(path)
          bus_number = read_decimal(path, "busnum")
          device_number = read_decimal(path, "devnum")
          return nil unless bus_number && device_number

          format("/dev/bus/usb/%<bus>03d/%<device>03d", bus: bus_number, device: device_number)
        end

        def read_hex(path, attr)
          content = read_string(path, attr)
          return 0 if content.nil? || content.empty?

          content.include?(".") ? decimal_version_to_bcd(content) : content.to_i(16)
        end

        def read_decimal(path, attr)
          Integer(read_string(path, attr), 10)
        rescue ArgumentError, TypeError
          nil
        end

        def read_string(path, attr)
          File.read(File.join(path, attr)).strip
        rescue Errno::ENOENT
          nil
        end

        def decimal_version_to_bcd(content)
          major, minor = content.split(".", 2)
          ((major.to_i & 0xFF) << 8) | ((minor.to_i & 0x0F) << 4)
        end

        def bcd_major(value)
          (value >> 8) & 0xFF
        end

        def bcd_minor(value)
          (value >> 4) & 0x0F
        end

        def bcd_subminor(value)
          value & 0x0F
        end
      end
    end
  end
end
