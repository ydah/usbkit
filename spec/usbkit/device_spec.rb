# frozen_string_literal: true

RSpec.describe UsbKit::Device do
  subject(:device) { described_class.new(device_attributes) }

  let(:handle) { instance_double("USBHandle", close: nil, manufacturer_name: "UsbKit", product_name: "Demo Device", serial_number: "ABC123") }
  let(:setup) do
    {
      request_type: :vendor,
      recipient: :device,
      request: 1,
      value: 2,
      index: 3
    }
  end

  before do
    allow(mock_backend).to receive(:open_device).and_return(handle)
    allow(mock_backend).to receive(:close_device)
    allow(mock_backend).to receive(:set_configuration)
    allow(mock_backend).to receive(:claim_interface)
    allow(mock_backend).to receive(:release_interface)
    allow(mock_backend).to receive(:set_alternate_interface)
    allow(mock_backend).to receive(:control_transfer_in).and_return(status: :ok, data: "in")
    allow(mock_backend).to receive(:control_transfer_out).and_return(status: :ok, bytes_written: 3)
    allow(mock_backend).to receive(:bulk_transfer_in).and_return(status: :ok, data: "bulk")
    allow(mock_backend).to receive(:bulk_transfer_out).and_return(status: :ok, bytes_written: 4)
    allow(mock_backend).to receive(:isochronous_transfer_in).and_return(
      data: "abcd",
      packets: [
        { status: :ok, data: "ab" },
        { status: :stall, data: "cd" }
      ]
    )
    allow(mock_backend).to receive(:isochronous_transfer_out).and_return(
      packets: [
        { status: :ok, bytes_written: 2 },
        { status: :stall, bytes_written: 0 }
      ]
    )
    allow(mock_backend).to receive(:clear_halt)
    allow(mock_backend).to receive(:reset_device)
  end

  it "exposes readonly descriptor properties" do
    expect(device.vendor_id).to eq(0x1234)
    expect(device.product_id).to eq(0x5678)
    expect(device.device_class).to eq(0x02)
    expect(device.device_subclass).to eq(0x01)
    expect(device.device_protocol).to eq(0x01)
    expect(device.device_version_major).to eq(1)
    expect(device.device_version_minor).to eq(2)
    expect(device.device_version_subminor).to eq(3)
    expect(device.usb_version_major).to eq(2)
    expect(device.usb_version_minor).to eq(0)
    expect(device.usb_version_subminor).to eq(1)
    expect(device.manufacturer_name).to eq("UsbKit")
    expect(device.product_name).to eq("Demo Device")
    expect(device.serial_number).to eq("ABC123")
  end

  it "builds configuration objects from backend data" do
    expect(device.configurations.length).to eq(2)
    expect(device.configuration.configuration_value).to eq(1)
  end

  it "starts closed" do
    expect(device).not_to be_opened
  end

  it "opens the device via the backend" do
    device.open

    expect(mock_backend).to have_received(:open_device).with(:raw_device)
    expect(device).to be_opened
  end

  it "does not reopen an already opened device" do
    2.times { device.open }

    expect(mock_backend).to have_received(:open_device).once
  end

  it "closes the device via the backend" do
    device.open
    device.close

    expect(mock_backend).to have_received(:close_device).with(handle)
    expect(device).not_to be_opened
  end

  it "returns nil when closing a closed device" do
    expect(device.close).to be_nil
  end

  it "forgets a device and prevents reopening" do
    device.forget

    expect do
      device.open
    end.to raise_error(UsbKit::DeviceNotFoundError)
  end

  it "wraps a session around a block" do
    result = device.with_session(&:opened?)

    expect(result).to be(true)
    expect(device).not_to be_opened
  end

  it "requires a block for with_session" do
    expect do
      device.with_session
    end.to raise_error(ArgumentError, /block is required/i)
  end

  it "selects a configuration" do
    device.open
    device.select_configuration(2)

    expect(mock_backend).to have_received(:set_configuration).with(handle, 2)
    expect(device.configuration.configuration_value).to eq(2)
  end

  it "rejects unknown configurations" do
    device.open

    expect do
      device.select_configuration(99)
    end.to raise_error(UsbKit::ConfigurationError)
  end

  it "claims an interface" do
    device.open
    device.claim_interface(0)

    expect(mock_backend).to have_received(:claim_interface).with(handle, 0)
    expect(device.configuration.interfaces.first).to be_claimed
  end

  it "releases an interface" do
    device.open
    device.claim_interface(0)
    device.release_interface(0)

    expect(mock_backend).to have_received(:release_interface).with(handle, 0)
    expect(device.configuration.interfaces.first).not_to be_claimed
  end

  it "rejects unknown interfaces on claim" do
    device.open

    expect do
      device.claim_interface(9)
    end.to raise_error(UsbKit::InterfaceError)
  end

  it "selects alternate interfaces" do
    device.open
    device.select_alternate_interface(0, 1)

    expect(mock_backend).to have_received(:set_alternate_interface).with(handle, 0, 1)
    expect(device.configuration.interfaces.first.alternate.alternate_setting).to eq(1)
  end

  it "rejects unknown alternate interfaces" do
    device.open

    expect do
      device.select_alternate_interface(0, 9)
    end.to raise_error(UsbKit::InterfaceError)
  end

  it "releases claimed interfaces automatically on close" do
    device.open
    device.claim_interface(0)
    device.close

    expect(mock_backend).to have_received(:release_interface).with(handle, 0)
  end

  it "performs control transfer in" do
    device.open
    result = device.control_transfer_in(setup, 8)

    expect(result).to be_a(UsbKit::InTransferResult)
    expect(result.data).to eq("in")
  end

  it "performs control transfer out" do
    device.open
    result = device.control_transfer_out(setup, "out")

    expect(result).to be_a(UsbKit::OutTransferResult)
    expect(result.bytes_written).to eq(3)
  end

  it "performs transfer in" do
    device.open
    result = device.transfer_in(1, 64)

    expect(mock_backend).to have_received(:bulk_transfer_in).with(handle, 1, 64, timeout: 5000)
    expect(result.data).to eq("bulk")
  end

  it "performs transfer out" do
    device.open
    result = device.transfer_out(1, "data")

    expect(mock_backend).to have_received(:bulk_transfer_out).with(handle, 1, "data", timeout: 5000)
    expect(result.bytes_written).to eq(4)
  end

  it "performs isochronous transfer in" do
    device.open
    result = device.isochronous_transfer_in(1, [2, 2])

    expect(result).to be_a(UsbKit::IsochronousInTransferResult)
    expect(result.packets.length).to eq(2)
  end

  it "performs isochronous transfer out" do
    device.open
    result = device.isochronous_transfer_out(1, "ab", [2])

    expect(result).to be_a(UsbKit::IsochronousOutTransferResult)
    expect(result.packets.first.bytes_written).to eq(2)
  end

  it "wraps unimplemented isochronous support as UsbKit::Error" do
    allow(mock_backend).to receive(:isochronous_transfer_in).and_raise(NotImplementedError, "missing")
    device.open

    expect do
      device.isochronous_transfer_in(1, [2])
    end.to raise_error(UsbKit::Error, "missing")
  end

  it "clears halt with an endpoint direction bit" do
    device.open
    device.clear_halt(:in, 1)

    expect(mock_backend).to have_received(:clear_halt).with(handle, 0x81)
  end

  it "rejects invalid halt directions" do
    device.open

    expect do
      device.clear_halt(:sideways, 1)
    end.to raise_error(ArgumentError, /Invalid direction/)
  end

  it "resets the device" do
    device.open
    device.reset

    expect(mock_backend).to have_received(:reset_device).with(handle)
  end

  it "serializes itself to a hash" do
    hash = device.to_h

    expect(hash[:vendor_id]).to eq(0x1234)
    expect(hash[:configurations].length).to eq(2)
  end

  it "builds an async proxy" do
    expect(device.async).to be_a(UsbKit::Async::AsyncProxy)
  end

  it "requires open for select_configuration" do
    expect { device.select_configuration(1) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for claim_interface" do
    expect { device.claim_interface(0) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for release_interface" do
    expect { device.release_interface(0) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for select_alternate_interface" do
    expect { device.select_alternate_interface(0, 1) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for control_transfer_in" do
    expect { device.control_transfer_in(setup, 8) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for control_transfer_out" do
    expect { device.control_transfer_out(setup, "a") }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for transfer_in" do
    expect { device.transfer_in(1, 8) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for transfer_out" do
    expect { device.transfer_out(1, "a") }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for isochronous_transfer_in" do
    expect { device.isochronous_transfer_in(1, [2]) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for isochronous_transfer_out" do
    expect { device.isochronous_transfer_out(1, "a", [1]) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for clear_halt" do
    expect { device.clear_halt(:in, 1) }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "requires open for reset" do
    expect { device.reset }.to raise_error(UsbKit::DeviceNotOpenedError)
  end

  it "rejects invalid setup payloads" do
    device.open

    expect do
      device.control_transfer_in({ request_type: :standard }, 8)
    end.to raise_error(ArgumentError, /Missing setup keys/)
  end

  it "rejects invalid request types" do
    device.open

    expect do
      device.control_transfer_in(setup.merge(request_type: :custom), 8)
    end.to raise_error(ArgumentError, /Invalid request type/)
  end

  it "rejects invalid recipients" do
    device.open

    expect do
      device.control_transfer_in(setup.merge(recipient: :pipe), 8)
    end.to raise_error(ArgumentError, /Invalid recipient/)
  end

  it "rejects non-integer request values" do
    device.open

    expect do
      device.control_transfer_in(setup.merge(request: "1"), 8)
    end.to raise_error(ArgumentError, /request must be an Integer/)
  end

  it "hydrates strings from the opened handle when missing" do
    nameless_device = described_class.new(device_attributes(manufacturer_name: nil, product_name: nil, serial_number: nil))

    nameless_device.open

    expect(nameless_device.manufacturer_name).to eq("UsbKit")
    expect(nameless_device.product_name).to eq("Demo Device")
    expect(nameless_device.serial_number).to eq("ABC123")
  end
end
