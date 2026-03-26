# frozen_string_literal: true

module UsbKit
  ##
  # WebUSB-style device filter matcher.
  #
  class Filter
    ALLOWED_KEYS = %i[vendor_id product_id class_code subclass_code protocol_code serial_number].freeze

    KEY_MAP = {
      vendor_id: :vendor_id,
      product_id: :product_id,
      class_code: :device_class,
      subclass_code: :device_subclass,
      protocol_code: :device_protocol,
      serial_number: :serial_number
    }.freeze

    # @param filters [Array<Hash>]
    # @raise [ArgumentError] when a filter contains unsupported keys
    # @return [void]
    def initialize(filters)
      @filters = Array(filters).map { |filter| validate_and_normalize(filter) }.freeze
    end

    # @param device_attrs [Hash]
    # @return [Boolean]
    def match?(device_attrs)
      return true if @filters.empty?

      @filters.any? { |filter| filter_matches?(filter, device_attrs) }
    end

    private

    def validate_and_normalize(filter)
      raise ArgumentError, "Filter must be a Hash" unless filter.is_a?(Hash)

      unknown_keys = filter.keys - ALLOWED_KEYS
      raise ArgumentError, "Unknown filter keys: #{unknown_keys.inspect}" unless unknown_keys.empty?

      filter.each_with_object({}) do |(key, value), normalized|
        normalized[KEY_MAP.fetch(key)] = value
      end.freeze
    end

    def filter_matches?(filter, attrs)
      filter.all? { |key, value| attrs[key] == value }
    end
  end
end
