#!/usr/bin/env ruby
# frozen_string_literal: true

require "usbkit"

context = UsbKit::Context.new
devices = context.get_devices

puts "Connected USB devices: #{devices.length}"
devices.each do |device|
  puts "#{device.manufacturer_name} #{device.product_name}"
  puts "  Vendor:  0x#{device.vendor_id.to_s(16).rjust(4, '0')}"
  puts "  Product: 0x#{device.product_id.to_s(16).rjust(4, '0')}"
  puts "  Serial:  #{device.serial_number || '(none)'}"
end
