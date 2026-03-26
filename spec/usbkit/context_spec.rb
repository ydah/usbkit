# frozen_string_literal: true

RSpec.describe UsbKit::Context do
  subject(:context) { described_class.new }

  let(:allowed_device) { device_attributes }
  let(:blocked_device) { device_attributes(device_class: 0x03, serial_number: "BLOCKED") }

  before do
    allow(mock_backend).to receive(:enumerate_devices).and_return([allowed_device, blocked_device])
  end

  it "enumerates only unblocked devices" do
    devices = context.get_devices

    expect(devices.length).to eq(1)
    expect(devices.first.vendor_id).to eq(0x1234)
  end

  it "filters enumerated devices" do
    devices = context.get_devices(filters: [{ vendor_id: 0x1234 }])

    expect(devices.length).to eq(1)
  end

  it "returns the first matched device for request_device" do
    device = context.request_device(filters: [{ vendor_id: 0x1234 }])

    expect(device).to be_a(UsbKit::Device)
    expect(device.serial_number).to eq("ABC123")
  end

  it "raises when no device matches request_device" do
    expect do
      context.request_device(filters: [{ vendor_id: 0x9999 }])
    end.to raise_error(UsbKit::DeviceNotFoundError)
  end

  it "rejects missing request filters" do
    expect do
      context.request_device(filters: [])
    end.to raise_error(ArgumentError, /filters are required/)
  end

  it "registers connect callbacks" do
    callback = proc { nil }

    expect(context.on(:connect, &callback)).to eq(context)
  end

  it "rejects unsupported callbacks" do
    expect do
      context.on(:attach) { nil }
    end.to raise_error(ArgumentError, /Unsupported event type/)
  end

  it "requires a block when registering callbacks" do
    expect do
      context.on(:connect)
    end.to raise_error(ArgumentError, /block is required/i)
  end

  it "dispatches connect and disconnect events while monitoring" do
    events = []
    context.on(:connect) { |event| events << [:connect, event.device.serial_number] }
    context.on(:disconnect) { |event| events << [:disconnect, event.device.serial_number] }

    allow(mock_backend).to receive(:enumerate_devices).and_return(
      [allowed_device],
      [allowed_device.merge(serial_number: "NEXT")],
      []
    )

    thread = context.start_event_monitoring(interval: 0.01)
    sleep 0.05
    context.stop_event_monitoring
    thread&.join

    expect(events).to include([:connect, "NEXT"])
    expect(events).to include([:disconnect, "ABC123"])
  end
end
