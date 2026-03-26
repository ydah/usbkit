# frozen_string_literal: true

require "usbkit/async"

RSpec.describe UsbKit::Async do
  let(:device) { instance_double(UsbKit::Device) }

  describe UsbKit::Async::Future do
    it "returns thread results" do
      future = described_class.new { 42 }

      expect(future.value).to eq(42)
      expect(future).to be_ready
    end

    it "raises on timeout" do
      future = described_class.new do
        sleep 0.1
        42
      end

      expect do
        future.value(timeout: 0.01)
      end.to raise_error(UsbKit::TimeoutError)
    end
  end

  describe UsbKit::Async::AsyncProxy do
    it "dispatches transfer methods in a thread" do
      allow(device).to receive(:transfer_in).with(1, 8).and_return("ok")

      future = described_class.new(device).transfer_in(1, 8)

      expect(future.value).to eq("ok")
    end
  end
end
