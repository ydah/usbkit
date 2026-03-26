# frozen_string_literal: true

RSpec.describe UsbKit::Configuration do
  let(:attributes) do
    {
      configuration_value: 1,
      configuration_name: "Default",
      interfaces: [
        {
          interface_number: 0,
          alternate_setting: 0,
          claimed: false,
          alternates: [
            {
              alternate_setting: 0,
              interface_class: 0xFF,
              interface_subclass: 0,
              interface_protocol: 0,
              interface_name: "Vendor",
              endpoints: []
            }
          ]
        }
      ]
    }
  end

  it "builds interface objects" do
    configuration = described_class.new(attributes)

    expect(configuration.interfaces.first).to be_a(UsbKit::Interface)
  end

  it "preserves configuration metadata" do
    configuration = described_class.new(attributes)

    expect(configuration.configuration_value).to eq(1)
    expect(configuration.configuration_name).to eq("Default")
  end

  it "serializes nested interfaces" do
    configuration = described_class.new(attributes)

    expect(configuration.to_h[:interfaces].length).to eq(1)
  end

  it "freezes the instance" do
    expect(described_class.new(attributes)).to be_frozen
  end
end
