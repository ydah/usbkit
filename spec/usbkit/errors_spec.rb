# frozen_string_literal: true

RSpec.describe "UsbKit errors" do
  it "keeps all domain errors under UsbKit::Error" do
    [
      UsbKit::DeviceNotFoundError,
      UsbKit::DeviceAccessError,
      UsbKit::DeviceBusyError,
      UsbKit::DeviceNotOpenedError,
      UsbKit::TransferError,
      UsbKit::ConfigurationError,
      UsbKit::InterfaceError,
      UsbKit::BackendNotAvailableError,
      UsbKit::TimeoutError
    ].each do |klass|
      expect(klass).to be < UsbKit::Error
    end
  end

  it "keeps timeout errors under transfer errors" do
    expect(UsbKit::TimeoutError).to be < UsbKit::TransferError
  end

  it "stores transfer status on transfer errors" do
    error = UsbKit::TransferError.new("stall", status: :stall)

    expect(error.status).to eq(:stall)
    expect(error.message).to eq("stall")
  end

  it "defaults timeout status to timeout" do
    error = UsbKit::TimeoutError.new

    expect(error.status).to eq(:timeout)
  end
end
