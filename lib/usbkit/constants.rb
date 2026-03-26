# frozen_string_literal: true

module UsbKit
  ##
  # Direction enum used by endpoints and transfers.
  #
  module Direction
    IN = :in
    OUT = :out

    ALL = [IN, OUT].freeze

    # @param value [Object]
    # @return [Boolean]
    def self.valid?(value)
      ALL.include?(value)
    end
  end

  ##
  # Endpoint transfer type enum.
  #
  module EndpointType
    BULK = :bulk
    INTERRUPT = :interrupt
    ISOCHRONOUS = :isochronous

    ALL = [BULK, INTERRUPT, ISOCHRONOUS].freeze

    # @param value [Object]
    # @return [Boolean]
    def self.valid?(value)
      ALL.include?(value)
    end
  end

  ##
  # Control transfer request type enum.
  #
  module RequestType
    STANDARD = :standard
    CLASS = :class
    VENDOR = :vendor

    ALL = [STANDARD, CLASS, VENDOR].freeze

    # @param value [Object]
    # @return [Boolean]
    def self.valid?(value)
      ALL.include?(value)
    end
  end

  ##
  # Control transfer recipient enum.
  #
  module Recipient
    DEVICE = :device
    INTERFACE = :interface
    ENDPOINT = :endpoint
    OTHER = :other

    ALL = [DEVICE, INTERFACE, ENDPOINT, OTHER].freeze

    # @param value [Object]
    # @return [Boolean]
    def self.valid?(value)
      ALL.include?(value)
    end
  end

  ##
  # Transfer status enum.
  #
  module TransferStatus
    OK = :ok
    STALL = :stall
    BABBLE = :babble

    ALL = [OK, STALL, BABBLE].freeze

    # @param value [Object]
    # @return [Boolean]
    def self.valid?(value)
      ALL.include?(value)
    end
  end
end
