# frozen_string_literal: true

module UsbKit
  class GemConfiguration
    attr_accessor :backend, :log_level, :transfer_timeout, :blocked_classes

    def initialize
      @backend = :auto
      @log_level = :warn
      @transfer_timeout = 5000
      @blocked_classes = default_blocked_classes
    end

    private

    def default_blocked_classes
      [
        0x01,
        0x03,
        0x08,
        0x0B,
        0x0E,
        0x10,
        0xE0
      ].freeze
    end
  end
end
