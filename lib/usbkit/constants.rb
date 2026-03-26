# frozen_string_literal: true

module UsbKit
  module Direction
    IN = :in
    OUT = :out

    ALL = [IN, OUT].freeze

    def self.valid?(value)
      ALL.include?(value)
    end
  end

  module EndpointType
    BULK = :bulk
    INTERRUPT = :interrupt
    ISOCHRONOUS = :isochronous

    ALL = [BULK, INTERRUPT, ISOCHRONOUS].freeze

    def self.valid?(value)
      ALL.include?(value)
    end
  end

  module RequestType
    STANDARD = :standard
    CLASS = :class
    VENDOR = :vendor

    ALL = [STANDARD, CLASS, VENDOR].freeze

    def self.valid?(value)
      ALL.include?(value)
    end
  end

  module Recipient
    DEVICE = :device
    INTERFACE = :interface
    ENDPOINT = :endpoint
    OTHER = :other

    ALL = [DEVICE, INTERFACE, ENDPOINT, OTHER].freeze

    def self.valid?(value)
      ALL.include?(value)
    end
  end

  module TransferStatus
    OK = :ok
    STALL = :stall
    BABBLE = :babble

    ALL = [OK, STALL, BABBLE].freeze

    def self.valid?(value)
      ALL.include?(value)
    end
  end
end
