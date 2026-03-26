# frozen_string_literal: true

RSpec.describe UsbKit::AlternateInterface do
  let(:attributes) do
    {
      alternate_setting: 1,
      interface_class: 0xFF,
      interface_subclass: 1,
      interface_protocol: 2,
      interface_name: "Vendor",
      endpoints: [
        {
          endpoint_number: 1,
          direction: :in,
          type: :interrupt,
          packet_size: 32
        }
      ]
    }
  end

  it "builds endpoint objects" do
    alternate = described_class.new(attributes)

    expect(alternate.endpoints.length).to eq(1)
    expect(alternate.endpoints.first).to be_a(UsbKit::Endpoint)
  end

  it "preserves attribute values" do
    alternate = described_class.new(attributes)

    expect(alternate.alternate_setting).to eq(1)
    expect(alternate.interface_name).to eq("Vendor")
  end

  it "serializes nested endpoints" do
    alternate = described_class.new(attributes)

    expect(alternate.to_h[:endpoints]).to eq(attributes[:endpoints])
  end

  it "freezes the instance" do
    expect(described_class.new(attributes)).to be_frozen
  end
end
