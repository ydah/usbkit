# frozen_string_literal: true

RSpec.describe "UsbKit transfer results" do
  it "builds an in transfer result" do
    result = UsbKit::InTransferResult.new(status: :ok, data: "abc")

    expect(result.status).to eq(:ok)
    expect(result.data).to eq("abc")
    expect(result).to be_frozen
  end

  it "builds an out transfer result" do
    result = UsbKit::OutTransferResult.new(status: :stall, bytes_written: 0)

    expect(result.status).to eq(:stall)
    expect(result.bytes_written).to eq(0)
  end

  it "builds an isochronous in packet" do
    packet = UsbKit::IsochronousInTransferPacket.new(status: :babble, data: "x")

    expect(packet.status).to eq(:babble)
    expect(packet.data).to eq("x")
  end

  it "builds an isochronous in transfer result from packet hashes" do
    result = UsbKit::IsochronousInTransferResult.new(
      packets: [
        { status: :ok, data: "ab" },
        { status: :stall, data: nil }
      ]
    )

    expect(result.packets.length).to eq(2)
    expect(result.data).to eq("ab")
  end

  it "builds an isochronous out transfer result from packet hashes" do
    result = UsbKit::IsochronousOutTransferResult.new(
      packets: [
        { status: :ok, bytes_written: 8 },
        { status: :stall, bytes_written: 0 }
      ]
    )

    expect(result.packets.length).to eq(2)
    expect(result.packets.first).to be_a(UsbKit::IsochronousOutTransferPacket)
  end

  it "rejects invalid statuses" do
    expect do
      UsbKit::InTransferResult.new(status: :timeout, data: nil)
    end.to raise_error(ArgumentError, /Invalid transfer status/)
  end
end
