# frozen_string_literal: true

require_relative "usbkit/version"
require_relative "usbkit/errors"
require_relative "usbkit/constants"
require_relative "usbkit/configuration"
require_relative "usbkit/endpoint"
require_relative "usbkit/alternate_interface"
require_relative "usbkit/interface"
require_relative "usbkit/usb_configuration"
require_relative "usbkit/transfer_results"
require_relative "usbkit/connection_event"
require_relative "usbkit/filter"
require_relative "usbkit/device"
require_relative "usbkit/context"
require_relative "usbkit/backend/base"

module UsbKit
  class << self
    attr_writer :config

    def config
      @config ||= GemConfiguration.new
    end

    def configure
      return enum_for(__method__) unless block_given?

      yield(config)
    end

    def backend
      @backend ||= resolve_backend
    end

    def reset_backend!
      @backend = nil
    end

    def context
      Context.new
    end

    private

    def resolve_backend
      case config.backend
      when :auto
        try_usb_ruby || try_usbfs || raise(BackendNotAvailableError, "No USB backend available")
      when :usb_ruby
        try_usb_ruby || raise(BackendNotAvailableError, "usb-ruby backend not available")
      when :usbfs
        try_usbfs || raise(BackendNotAvailableError, "usbfs backend not available")
      else
        raise ArgumentError, "Unknown backend: #{config.backend.inspect}"
      end
    end

    def try_usb_ruby
      require_relative "usbkit/backend/usb_ruby"
      Backend::UsbRuby.new
    rescue LoadError, BackendNotAvailableError
      nil
    end

    def try_usbfs
      return nil unless RUBY_PLATFORM.match?(/linux/i)

      require_relative "usbkit/backend/usbfs"
      Backend::Usbfs.new
    rescue LoadError, BackendNotAvailableError
      nil
    end
  end
end
