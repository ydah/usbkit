# frozen_string_literal: true

RSpec.describe UsbKit do
  it "has a version number" do
    expect(UsbKit::VERSION).not_to be_nil
  end

  it "exposes a default configuration" do
    expect(described_class.config).to be_a(UsbKit::GemConfiguration)
  end
end
