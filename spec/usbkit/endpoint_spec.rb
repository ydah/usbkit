# frozen_string_literal: true

RSpec.describe UsbKit::Endpoint do
  let(:attributes) do
    {
      endpoint_number: 1,
      direction: :in,
      type: :bulk,
      packet_size: 64
    }
  end

  it "builds an endpoint from backend attributes" do
    endpoint = described_class.new(attributes)

    expect(endpoint.endpoint_number).to eq(1)
    expect(endpoint.direction).to eq(:in)
    expect(endpoint.type).to eq(:bulk)
    expect(endpoint.packet_size).to eq(64)
  end

  it "serializes to a hash" do
    endpoint = described_class.new(attributes)

    expect(endpoint.to_h).to eq(attributes)
  end

  it "freezes the instance" do
    endpoint = described_class.new(attributes)

    expect(endpoint).to be_frozen
  end

  it "rejects invalid directions" do
    expect do
      described_class.new(attributes.merge(direction: :sideways))
    end.to raise_error(ArgumentError, /Invalid direction/)
  end

  it "rejects invalid endpoint types" do
    expect do
      described_class.new(attributes.merge(type: :control))
    end.to raise_error(ArgumentError, /Invalid endpoint type/)
  end
end
