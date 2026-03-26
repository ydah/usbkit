# frozen_string_literal: true

module UsbKit
  ##
  # Base UsbKit error.
  #
  class Error < StandardError; end

  ##
  # Raised when no device matches the requested filters.
  #
  class DeviceNotFoundError < Error; end

  ##
  # Raised for permissions and access failures.
  #
  class DeviceAccessError < Error; end

  ##
  # Raised when a device or interface is already in use.
  #
  class DeviceBusyError < Error; end

  ##
  # Raised when an operation requires an open device session.
  #
  class DeviceNotOpenedError < Error; end

  ##
  # Raised for USB transfer failures.
  #
  class TransferError < Error
    # @return [Symbol, nil] transfer failure status
    attr_reader :status

    # @param message [String]
    # @param status [Symbol, nil]
    # @return [void]
    def initialize(message = "Transfer failed", status: nil)
      @status = status
      super(message)
    end
  end

  ##
  # Raised when selecting a configuration fails.
  #
  class ConfigurationError < Error; end

  ##
  # Raised when claiming or selecting interfaces fails.
  #
  class InterfaceError < Error; end

  ##
  # Raised when no backend can satisfy the request.
  #
  class BackendNotAvailableError < Error; end

  ##
  # Raised when a transfer exceeds its timeout budget.
  #
  class TimeoutError < TransferError
    # @param message [String]
    # @param status [Symbol]
    # @return [void]
    def initialize(message = "Transfer timed out", status: :timeout)
      super(message, status: status)
    end
  end
end
