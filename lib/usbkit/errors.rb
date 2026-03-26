# frozen_string_literal: true

module UsbKit
  class Error < StandardError; end

  class DeviceNotFoundError < Error; end
  class DeviceAccessError < Error; end
  class DeviceBusyError < Error; end
  class DeviceNotOpenedError < Error; end

  class TransferError < Error
    attr_reader :status

    def initialize(message = "Transfer failed", status: nil)
      @status = status
      super(message)
    end
  end

  class ConfigurationError < Error; end
  class InterfaceError < Error; end
  class BackendNotAvailableError < Error; end

  class TimeoutError < TransferError
    def initialize(message = "Transfer timed out", status: :timeout)
      super(message, status: status)
    end
  end
end
