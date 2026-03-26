# frozen_string_literal: true

RSpec.describe UsbKit::GemConfiguration do
  subject(:configuration) { described_class.new }

  it "sets default backend selection" do
    expect(configuration.backend).to eq(:auto)
  end

  it "sets default log level" do
    expect(configuration.log_level).to eq(:warn)
  end

  it "sets default transfer timeout in milliseconds" do
    expect(configuration.transfer_timeout).to eq(5000)
  end

  it "defaults to the WebUSB blocked device classes" do
    expect(configuration.blocked_classes).to eq([0x01, 0x03, 0x08, 0x0B, 0x0E, 0x10, 0xE0])
  end

  it "allows backend overrides" do
    configuration.backend = :usb_ruby

    expect(configuration.backend).to eq(:usb_ruby)
  end

  it "allows timeout overrides" do
    configuration.transfer_timeout = 1000

    expect(configuration.transfer_timeout).to eq(1000)
  end

  it "allows blocked class overrides" do
    configuration.blocked_classes = [0xFF]

    expect(configuration.blocked_classes).to eq([0xFF])
  end
end
