# frozen_string_literal: true

require "usbkit/backend/usb_ruby"

RSpec.describe UsbKit::Backend::UsbRuby, :real_backend do
  let(:context) { double("USB::Context", devices: [usb_device], close: nil) }
  let(:descriptor) do
    double(
      "USB::DeviceDescriptor",
      vendor_id: 0x1234,
      product_id: 0x5678,
      device_class: 0x02,
      device_sub_class: 0x01,
      device_protocol: 0x01,
      bcd_device: 0x0210,
      bcd_usb: 0x0310,
      num_configurations: 1
    )
  end
  let(:endpoint) do
    double(
      "USB::EndpointDescriptor",
      endpoint_address: 0x81,
      transfer_type: :bulk,
      max_packet_size: 64
    )
  end
  let(:alternate) do
    double(
      "USB::InterfaceDescriptor",
      alternate_setting: 0,
      interface_class: 0xFF,
      interface_subclass: 0,
      interface_protocol: 0,
      interface_name: "Vendor",
      endpoints: [endpoint]
    )
  end
  let(:interface_descriptor) do
    double(
      "USB::InterfaceGroup",
      interface_number: 0,
      alternate_setting: 0,
      alternates: [alternate]
    )
  end
  let(:configuration_descriptor) do
    double(
      "USB::ConfigDescriptor",
      configuration_value: 1,
      configuration_name: "Default",
      interfaces: [interface_descriptor]
    )
  end
  let(:usb_device) do
    double(
      "USB::Device",
      device_descriptor: descriptor,
      bus_number: 1,
      device_address: 2,
      configurations: [configuration_descriptor],
      manufacturer_name: "UsbKit",
      product_name: "Demo Device",
      serial_number: "ABC123",
      open: handle,
      config_descriptor: configuration_descriptor
    )
  end
  let(:handle) do
    double(
      "USB::DeviceHandle",
      close: nil,
      set_configuration: nil,
      claim_interface: nil,
      release_interface: nil,
      set_interface_alt_setting: nil,
      control_transfer: "bytes",
      bulk_transfer: "bulk",
      clear_halt: nil,
      reset_device: nil
    )
  end

  before do
    stub_const("USB", Module.new) unless defined?(USB)
    USB.const_set(:Context, Class.new) unless defined?(USB::Context)
  end

  subject(:backend) { described_class.new(usb_context: context) }

  it "enumerates devices through the wrapper" do
    devices = backend.enumerate_devices

    expect(devices.first[:vendor_id]).to eq(0x1234)
    expect(devices.first[:configurations].first[:interfaces].first[:alternates].first[:endpoints].first[:direction]).to eq(:in)
  end

  it "opens and closes devices" do
    expect(backend.open_device(usb_device)).to eq(handle)

    backend.close_device(handle)
    expect(handle).to have_received(:close)
  end

  it "delegates configuration and interface management" do
    backend.set_configuration(handle, 1)
    backend.claim_interface(handle, 0)
    backend.release_interface(handle, 0)
    backend.set_alternate_interface(handle, 0, 1)

    expect(handle).to have_received(:set_configuration).with(1)
    expect(handle).to have_received(:claim_interface).with(0)
    expect(handle).to have_received(:release_interface).with(0)
    expect(handle).to have_received(:set_interface_alt_setting).with(0, 1)
  end

  it "builds bmRequestType values" do
    request_type = backend.send(
      :build_request_type,
      { request_type: :class, recipient: :endpoint },
      :in
    )

    expect(request_type).to eq(0xA2)
  end

  it "performs control transfer in" do
    allow(handle).to receive(:control_transfer).and_return("abc")

    result = backend.control_transfer_in(handle, { request_type: :vendor, recipient: :device, request: 1, value: 2, index: 3 }, 3)

    expect(result).to eq(status: :ok, data: "abc")
  end

  it "performs control transfer out" do
    allow(handle).to receive(:control_transfer).and_return(4)

    result = backend.control_transfer_out(handle, { request_type: :vendor, recipient: :device, request: 1, value: 2, index: 3 }, "data")

    expect(result).to eq(status: :ok, bytes_written: 4)
  end

  it "performs bulk transfer in" do
    allow(handle).to receive(:bulk_transfer).and_return("bulk")

    result = backend.bulk_transfer_in(handle, 1, 16, timeout: 10)

    expect(result).to eq(status: :ok, data: "bulk")
  end

  it "performs bulk transfer out" do
    allow(handle).to receive(:bulk_transfer).and_return(3)

    result = backend.bulk_transfer_out(handle, 1, "abc", timeout: 10)

    expect(result).to eq(status: :ok, bytes_written: 3)
  end

  it "maps access errors" do
    allow(handle).to receive(:bulk_transfer).and_raise(StandardError, "permission denied")

    expect do
      backend.bulk_transfer_in(handle, 1, 16, timeout: 10)
    end.to raise_error(UsbKit::DeviceAccessError)
  end

  it "maps timeout errors" do
    allow(handle).to receive(:bulk_transfer).and_raise(StandardError, "timeout")

    expect do
      backend.bulk_transfer_in(handle, 1, 16, timeout: 10)
    end.to raise_error(UsbKit::TimeoutError)
  end

  it "raises for missing isochronous support" do
    expect do
      backend.isochronous_transfer_in(handle, 1, [8])
    end.to raise_error(NotImplementedError)
  end
end
