# frozen_string_literal: true

RSpec.describe UsbKit::Filter do
  let(:device_attrs) do
    {
      vendor_id: 0x1234,
      product_id: 0x5678,
      device_class: 0x02,
      device_subclass: 0x01,
      device_protocol: 0x01,
      serial_number: "ABC123"
    }
  end

  it "matches vendor id filters" do
    expect(described_class.new([{ vendor_id: 0x1234 }]).match?(device_attrs)).to be(true)
  end

  it "matches product id filters" do
    expect(described_class.new([{ product_id: 0x5678 }]).match?(device_attrs)).to be(true)
  end

  it "maps class filters to device class fields" do
    expect(described_class.new([{ class_code: 0x02 }]).match?(device_attrs)).to be(true)
  end

  it "maps subclass filters to device subclass fields" do
    expect(described_class.new([{ subclass_code: 0x01 }]).match?(device_attrs)).to be(true)
  end

  it "maps protocol filters to device protocol fields" do
    expect(described_class.new([{ protocol_code: 0x01 }]).match?(device_attrs)).to be(true)
  end

  it "matches serial numbers" do
    expect(described_class.new([{ serial_number: "ABC123" }]).match?(device_attrs)).to be(true)
  end

  it "applies AND semantics within a filter" do
    filter = described_class.new([{ vendor_id: 0x1234, product_id: 0x5678 }])

    expect(filter.match?(device_attrs)).to be(true)
  end

  it "applies OR semantics across filters" do
    filter = described_class.new([{ vendor_id: 0x9999 }, { product_id: 0x5678 }])

    expect(filter.match?(device_attrs)).to be(true)
  end

  it "returns false when no filter matches" do
    expect(described_class.new([{ vendor_id: 0x9999 }]).match?(device_attrs)).to be(false)
  end

  it "allows empty filters to match all devices" do
    expect(described_class.new([]).match?(device_attrs)).to be(true)
  end

  it "rejects unknown filter keys" do
    expect do
      described_class.new([{ device_class: 0x02 }])
    end.to raise_error(ArgumentError, /Unknown filter keys/)
  end
end
