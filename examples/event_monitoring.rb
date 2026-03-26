#!/usr/bin/env ruby
# frozen_string_literal: true

require "usbkit"

context = UsbKit::Context.new

context.on(:connect) do |event|
  puts "Connected: #{event.device.product_name || event.device.serial_number}"
end

context.on(:disconnect) do |event|
  puts "Disconnected: #{event.device.product_name || event.device.serial_number}"
end

puts "Monitoring USB hotplug events. Press Ctrl+C to exit."
context.start_event_monitoring
sleep
