#!/usr/bin/env ruby
# frozen_string_literal: true

require "usbkit"

context = UsbKit::Context.new
device = context.request_device(filters: [{ vendor_id: 0x2341 }])

puts "Found device: #{device.product_name || 'Arduino'}"

device.with_session do |usb_device|
  usb_device.select_configuration(1)
  usb_device.claim_interface(2)

  usb_device.control_transfer_out(
    {
      request_type: :class,
      recipient: :interface,
      request: 0x22,
      value: 0x01,
      index: 0x02
    },
    nil
  )

  result = usb_device.transfer_in(5, 64)
  puts "Received: #{result.data.inspect}" if result.status == :ok
end
