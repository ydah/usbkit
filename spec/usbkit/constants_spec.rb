# frozen_string_literal: true

RSpec.describe "UsbKit constants" do
  {
    UsbKit::Direction => %i[in out],
    UsbKit::EndpointType => %i[bulk interrupt isochronous],
    UsbKit::RequestType => %i[standard class vendor],
    UsbKit::Recipient => %i[device interface endpoint other],
    UsbKit::TransferStatus => %i[ok stall babble]
  }.each do |constant_module, expected_values|
    describe constant_module do
      it "exposes all expected values" do
        expect(described_class::ALL).to eq(expected_values)
      end

      it "validates known values" do
        expected_values.each do |value|
          expect(described_class.valid?(value)).to be(true)
        end
      end

      it "rejects unknown values" do
        expect(described_class.valid?(:unknown)).to be(false)
      end
    end
  end
end
