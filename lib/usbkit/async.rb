# frozen_string_literal: true

module UsbKit
  module Async
    ##
    # Thread-backed future for asynchronous device operations.
    #
    class Future
      # @yieldreturn [Object]
      # @return [void]
      def initialize(&block)
        @thread = Thread.new(&block)
      end

      # @param timeout [Numeric, nil]
      # @raise [TimeoutError] when the background operation does not finish in time
      # @return [Object]
      def value(timeout: nil)
        @thread.join(timeout)
        raise TimeoutError, "Async operation timed out" if @thread.alive?

        @thread.value
      end

      # @return [Boolean]
      def ready?
        !@thread.alive?
      end
    end

    ##
    # Async wrapper around transfer-oriented device methods.
    #
    class AsyncProxy
      TRANSFER_METHODS = %i[
        transfer_in
        transfer_out
        control_transfer_in
        control_transfer_out
        isochronous_transfer_in
        isochronous_transfer_out
      ].freeze

      # @param device [Device]
      # @return [void]
      def initialize(device)
        @device = device
      end

      TRANSFER_METHODS.each do |method_name|
        define_method(method_name) do |*args|
          Future.new { @device.public_send(method_name, *args) }
        end
      end
    end
  end
end
