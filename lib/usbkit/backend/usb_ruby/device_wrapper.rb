# frozen_string_literal: true

module UsbKit
  module Backend
    class UsbRuby
      ##
      # Adapter that normalizes usb-ruby descriptors into UsbKit hashes.
      #
      class DeviceWrapper
        ENDPOINT_TYPE_MAP = {
          0 => :control,
          1 => EndpointType::ISOCHRONOUS,
          2 => EndpointType::BULK,
          3 => EndpointType::INTERRUPT
        }.freeze

        # @param usb_device [Object]
        # @return [void]
        def initialize(usb_device)
          @usb_device = usb_device
          @descriptor = usb_device.device_descriptor
        end

        # @return [Hash]
        def to_h
          {
            raw_device: @usb_device,
            vendor_id: value_for(@descriptor, :vendor_id, :id_vendor),
            product_id: value_for(@descriptor, :product_id, :id_product),
            device_class: value_for(@descriptor, :device_class, :b_device_class, default: 0),
            device_subclass: value_for(@descriptor, :device_sub_class, :device_subclass, :b_device_sub_class, default: 0),
            device_protocol: value_for(@descriptor, :device_protocol, :b_device_protocol, default: 0),
            device_version_major: bcd_major(value_for(@descriptor, :bcd_device, default: 0)),
            device_version_minor: bcd_minor(value_for(@descriptor, :bcd_device, default: 0)),
            device_version_subminor: bcd_subminor(value_for(@descriptor, :bcd_device, default: 0)),
            usb_version_major: bcd_major(value_for(@descriptor, :bcd_usb, default: 0)),
            usb_version_minor: bcd_minor(value_for(@descriptor, :bcd_usb, default: 0)),
            usb_version_subminor: bcd_subminor(value_for(@descriptor, :bcd_usb, default: 0)),
            manufacturer_name: value_for(@usb_device, :manufacturer_name, :manufacturer, default: nil),
            product_name: value_for(@usb_device, :product_name, :product, default: nil),
            serial_number: value_for(@usb_device, :serial_number, default: nil),
            configurations: extract_configurations,
            configuration_value: nil,
            bus_number: value_for(@usb_device, :bus_number, default: nil),
            device_address: value_for(@usb_device, :device_address, :address, default: nil)
          }
        end

        private

        def extract_configurations
          configurations = if @usb_device.respond_to?(:configurations)
                             Array(@usb_device.configurations)
                           else
                             count = value_for(@descriptor, :num_configurations, :b_num_configurations, default: 0)
                             Array.new(count) { |index| @usb_device.config_descriptor(index) }
                           end

          configurations.map { |configuration| extract_configuration(configuration) }
        rescue StandardError
          []
        end

        def extract_configuration(configuration)
          {
            configuration_value: value_for(configuration, :configuration_value, :b_configuration_value, default: 0),
            configuration_name: value_for(configuration, :configuration_name, :description, default: nil),
            interfaces: extract_interfaces(configuration)
          }
        end

        def extract_interfaces(configuration)
          interfaces = collection_for(configuration, :interfaces, :interface_descriptors)

          interfaces.each_with_index.map do |interface_descriptor, index|
            alternates = collection_for(interface_descriptor, :alternates, :alt_settings, :alternate_settings)
            alternates = [interface_descriptor] if alternates.empty?

            {
              interface_number: value_for(interface_descriptor, :interface_number, :b_interface_number, default: index),
              alternate_setting: value_for(alternates.first, :alternate_setting, :b_alternate_setting, default: 0),
              alternates: alternates.map { |alternate| extract_alternate(alternate) }
            }
          end
        end

        def extract_alternate(alternate)
          {
            alternate_setting: value_for(alternate, :alternate_setting, :b_alternate_setting, default: 0),
            interface_class: value_for(alternate, :interface_class, :b_interface_class, default: 0),
            interface_subclass: value_for(alternate, :interface_subclass, :b_interface_sub_class, default: 0),
            interface_protocol: value_for(alternate, :interface_protocol, :b_interface_protocol, default: 0),
            interface_name: value_for(alternate, :interface_name, :description, default: nil),
            endpoints: extract_endpoints(alternate)
          }
        end

        def extract_endpoints(alternate)
          collection_for(alternate, :endpoints, :endpoint_descriptors).map do |endpoint|
            address = value_for(endpoint, :endpoint_address, :b_endpoint_address, default: 0)
            {
              endpoint_number: address & 0x0F,
              direction: (address & 0x80).zero? ? Direction::OUT : Direction::IN,
              type: endpoint_type(endpoint),
              packet_size: value_for(endpoint, :max_packet_size, :w_max_packet_size, default: 0)
            }
          end
        end

        def endpoint_type(endpoint)
          raw_type = value_for(endpoint, :transfer_type, :attributes, default: EndpointType::BULK)
          return raw_type if EndpointType.valid?(raw_type)

          mapped = ENDPOINT_TYPE_MAP[raw_type.to_i & 0x03]
          EndpointType.valid?(mapped) ? mapped : EndpointType::BULK
        end

        def collection_for(object, *methods)
          methods.each do |method_name|
            return Array(object.public_send(method_name)) if object.respond_to?(method_name)
          end

          []
        end

        def value_for(object, *methods, default: nil)
          methods.each do |method_name|
            return object.public_send(method_name) if object.respond_to?(method_name)
          end

          default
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
