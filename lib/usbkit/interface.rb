# frozen_string_literal: true

module UsbKit
  ##
  # Immutable USB interface descriptor.
  #
  class Interface
    # @return [Integer] interface number
    # @return [AlternateInterface, nil] currently selected alternate
    # @return [Array<AlternateInterface>] available alternates
    # @return [Boolean] whether the interface is claimed
    attr_reader :interface_number, :alternate, :alternates, :claimed
    alias claimed? claimed

    # @param attrs [Hash]
    # @return [void]
    def initialize(attrs)
      @interface_number = attrs.fetch(:interface_number)
      @alternates = Array(attrs.fetch(:alternates, [])).map { |alternate| build_alternate(alternate) }.freeze
      @alternate = resolve_alternate(attrs[:alternate_setting])
      @claimed = attrs.fetch(:claimed, false)
      freeze
    end

    # @return [Hash]
    def to_h
      {
        interface_number: interface_number,
        claimed: claimed,
        alternate_setting: alternate&.alternate_setting,
        alternates: alternates.map(&:to_h)
      }
    end

    # @return [String]
    def inspect
      "#<#{self.class} interface_number=#{interface_number.inspect} claimed=#{claimed.inspect}>"
    end

    private

    def build_alternate(alternate)
      alternate.is_a?(AlternateInterface) ? alternate : AlternateInterface.new(alternate)
    end

    def resolve_alternate(selected_setting)
      return alternates.first if selected_setting.nil?

      alternates.find { |alternate| alternate.alternate_setting == selected_setting } || alternates.first
    end
  end
end
