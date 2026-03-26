# frozen_string_literal: true

RSpec.describe UsbKit::Interface do
  let(:attributes) do
    {
      interface_number: 2,
      alternate_setting: 1,
      claimed: true,
      alternates: [
        {
          alternate_setting: 0,
          interface_class: 0xFF,
          interface_subclass: 0,
          interface_protocol: 0,
          interface_name: "Alt0",
          endpoints: []
        },
        {
          alternate_setting: 1,
          interface_class: 0xFF,
          interface_subclass: 1,
          interface_protocol: 1,
          interface_name: "Alt1",
          endpoints: []
        }
      ]
    }
  end

  it "builds alternate interface objects" do
    interface = described_class.new(attributes)

    expect(interface.alternates.length).to eq(2)
    expect(interface.alternates.first).to be_a(UsbKit::AlternateInterface)
  end

  it "selects the requested alternate" do
    interface = described_class.new(attributes)

    expect(interface.alternate.alternate_setting).to eq(1)
  end

  it "marks the interface as claimed" do
    interface = described_class.new(attributes)

    expect(interface.claimed?).to be(true)
  end

  it "serializes nested alternates" do
    interface = described_class.new(attributes)

    expect(interface.to_h[:alternates].length).to eq(2)
  end

  it "freezes the instance" do
    expect(described_class.new(attributes)).to be_frozen
  end
end
