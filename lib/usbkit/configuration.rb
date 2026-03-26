# frozen_string_literal: true

module UsbKit
  ##
  # Gem-level UsbKit configuration.
  #
  class GemConfiguration
    # @return [Symbol] :auto, :usb_ruby, or :usbfs
    # @return [Symbol] selected log level
    # @return [Integer] transfer timeout in milliseconds
    # @return [Array<Integer>] blocked USB class codes
    attr_accessor :backend, :log_level, :transfer_timeout, :blocked_classes

    # @return [void]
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
