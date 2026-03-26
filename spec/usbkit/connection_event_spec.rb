# frozen_string_literal: true

RSpec.describe UsbKit::ConnectionEvent do
  let(:device) { UsbKit::Device.new(device_attributes) }

  it "builds connection events" do
    event = described_class.new(type: :connect, device: device)

    expect(event.type).to eq(:connect)
    expect(event.device).to eq(device)
    expect(event).to be_frozen
  end

  it "rejects unsupported event types" do
    expect do
      described_class.new(type: :attach, device: device)
    end.to raise_error(ArgumentError, /Invalid event type/)
  end
end
