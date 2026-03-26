# frozen_string_literal: true

module DeviceFixtureHelper
  def mock_backend
    RSpec.current_example.metadata.fetch(:mock_backend)
  end

  def device_attributes(overrides = {})
    base = {
      raw_device: :raw_device,
      vendor_id: 0x1234,
      product_id: 0x5678,
      device_class: 0x02,
      device_subclass: 0x01,
      device_protocol: 0x01,
      device_version_major: 1,
      device_version_minor: 2,
      device_version_subminor: 3,
      manufacturer_name: "UsbKit",
      product_name: "Demo Device",
      serial_number: "ABC123",
      usb_version_major: 2,
      usb_version_minor: 0,
      usb_version_subminor: 1,
      configuration_value: 1,
      bus_number: 1,
      device_address: 2,
      configurations: [
        {
          configuration_value: 1,
          configuration_name: "Default",
          interfaces: [
            {
              interface_number: 0,
              alternate_setting: 0,
              alternates: [
                {
                  alternate_setting: 0,
                  interface_class: 0xFF,
                  interface_subclass: 0x00,
                  interface_protocol: 0x00,
                  interface_name: "Vendor",
                  endpoints: [
                    {
                      endpoint_number: 1,
                      direction: :in,
                      type: :bulk,
                      packet_size: 64
                    },
                    {
                      endpoint_number: 1,
                      direction: :out,
                      type: :bulk,
                      packet_size: 64
                    }
                  ]
                },
                {
                  alternate_setting: 1,
                  interface_class: 0xFF,
                  interface_subclass: 0x01,
                  interface_protocol: 0x01,
                  interface_name: "Vendor Alt",
                  endpoints: [
                    {
                      endpoint_number: 2,
                      direction: :in,
                      type: :interrupt,
                      packet_size: 32
                    }
                  ]
                }
              ]
            }
          ]
        },
        {
          configuration_value: 2,
          configuration_name: "Secondary",
          interfaces: [
            {
              interface_number: 1,
              alternate_setting: 0,
              alternates: [
                {
                  alternate_setting: 0,
                  interface_class: 0x0A,
                  interface_subclass: 0x00,
                  interface_protocol: 0x00,
                  interface_name: "CDC",
                  endpoints: [
                    {
                      endpoint_number: 3,
                      direction: :in,
                      type: :interrupt,
                      packet_size: 16
                    }
                  ]
                }
              ]
            }
          ]
        }
      ]
    }

    merge_device_attributes(base, overrides)
  end

  private

  def merge_device_attributes(base, overrides)
    base.merge(overrides)
  end
end

RSpec.configure do |config|
  config.include DeviceFixtureHelper
end
