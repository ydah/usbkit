<div align="center">

# UsbKit

<p align="center">
  <a href="https://rubygems.org/gems/usbkit"><img src="https://img.shields.io/gem/v/usbkit?style=flat-square&amp;label=gem&amp;color=319e8c&amp;logo=rubygems&amp;logoColor=white" alt="RubyGems version"></a>
  <a href="https://rubygems.org/gems/usbkit"><img src="https://img.shields.io/gem/dt/usbkit?style=flat-square&amp;label=downloads&amp;color=4d69af" alt="Total RubyGems downloads"></a>
  <a href="usbkit.gemspec"><img src="https://img.shields.io/badge/Ruby-3.1%2B-cc342d?style=flat-square&amp;logo=ruby&amp;logoColor=white" alt="Ruby &gt;= 3.1"></a>
  <a href="https://github.com/ydah/usbkit/actions/workflows/main.yml"><img src="https://img.shields.io/github/actions/workflow/status/ydah/usbkit/main.yml?style=flat-square&amp;branch=main&amp;label=CI" alt="CI status"></a>
  <a href="LICENSE.txt"><img src="https://img.shields.io/badge/license-MIT-356aa0?style=flat-square" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://github.com/ydah/usbkit/actions/workflows/codeql.yml"><img src="https://img.shields.io/github/actions/workflow/status/ydah/usbkit/codeql.yml?style=flat-square&amp;branch=main&amp;label=CodeQL" alt="CodeQL status"></a>
  <a href="https://github.com/ydah/usbkit/actions/workflows/zizmor.yml"><img src="https://img.shields.io/github/actions/workflow/status/ydah/usbkit/zizmor.yml?style=flat-square&amp;branch=main&amp;label=zizmor" alt="zizmor status"></a>
  <a href="CHANGELOG.md"><img src="https://img.shields.io/badge/changelog-history-626b80?style=flat-square" alt="Changelog"></a>
  <a href="https://github.com/ydah/usbkit/issues"><img src="https://img.shields.io/github/issues/ydah/usbkit?style=flat-square&amp;label=issues" alt="Open issues"></a>
</p>

<p align="center">
  <a href="#installation">Installation</a> · <a href="#quick-start">Quick Start</a> · <a href="#development">Development</a> · <a href="#contributing">Contributing</a> · <a href="#license">License</a>
</p>

</div>

UsbKit is a Ruby gem that brings a WebUSB-style API to Ruby applications. It exposes `Context`, `Device`, descriptor objects, transfer result objects, hotplug callbacks, and an async wrapper while keeping the public API close to the WebUSB mental model.

## Installation

Add the gem to your application:

```ruby
gem "usbkit"
```

Or install it directly:

```bash
gem install usbkit
```

UsbKit uses `usb-ruby` as the primary backend and falls back to Linux `usbfs` where available.

## System Requirements

- Ruby 3.1+
- `libusb` when using the `usb-ruby` backend

Install `libusb` with one of the following:

```bash
brew install libusb
sudo apt-get install libusb-1.0-0-dev
choco install libusb
```

## Quick Start

```ruby
require "usbkit"

context = UsbKit::Context.new
devices = context.get_devices

devices.each do |device|
  puts "#{device.vendor_id.to_s(16)}:#{device.product_id.to_s(16)} #{device.product_name}"
end
```

Request a device and communicate with it:

```ruby
require "usbkit"

context = UsbKit::Context.new
device = context.request_device(filters: [{ vendor_id: 0x2341 }])

device.with_session do |usb_device|
  usb_device.select_configuration(1)
  usb_device.claim_interface(0)
  result = usb_device.transfer_in(1, 64)
  puts result.data if result.status == :ok
end
```

## API Overview

### `UsbKit::Context`

- `get_devices(filters: nil)` enumerates visible devices
- `request_device(filters:)` returns the first matching device
- `on(:connect)` and `on(:disconnect)` register hotplug callbacks
- `start_event_monitoring` and `stop_event_monitoring` manage the polling thread

### `UsbKit::Device`

- Session: `open`, `close`, `forget`, `with_session`
- Configuration: `select_configuration`
- Interfaces: `claim_interface`, `release_interface`, `select_alternate_interface`
- Transfers: `control_transfer_in`, `control_transfer_out`, `transfer_in`, `transfer_out`
- Utilities: `clear_halt`, `reset`
- Async: `async.transfer_in(...)`

## WebUSB Mapping

| WebUSB | UsbKit |
| --- | --- |
| `navigator.usb` | `UsbKit::Context` |
| `USBDevice` | `UsbKit::Device` |
| `USBConfiguration` | `UsbKit::Configuration` |
| `USBInterface` | `UsbKit::Interface` |
| `USBAlternateInterface` | `UsbKit::AlternateInterface` |
| `USBEndpoint` | `UsbKit::Endpoint` |

## Backend Selection

UsbKit resolves a backend automatically by default:

```ruby
UsbKit.backend
```

You can pin a backend explicitly:

```ruby
UsbKit.configure do |config|
  config.backend = :usb_ruby
  config.transfer_timeout = 2_000
end
```

Available values:

- `:auto`
- `:usb_ruby`
- `:usbfs` on Linux only

## Async Usage

```ruby
future = device.async.transfer_in(1, 64)
result = future.value(timeout: 1.0)
```

The async wrapper uses a Ruby `Thread` and returns a `UsbKit::Async::Future`.

## Troubleshooting

- `BackendNotAvailableError`: install `usb-ruby` and ensure `libusb` is available.
- `DeviceAccessError`: fix OS-level permissions for the device node.
- `DeviceNotOpenedError`: call `open` or use `with_session`.
- `TimeoutError`: increase `UsbKit.config.transfer_timeout`.

On Linux you may need a udev rule for non-root access. On macOS you typically need `libusb` installed via Homebrew.

## Development

Install dependencies and run the verification suite:

```bash
bundle install
bundle exec rspec
bundle exec yard doc --output-dir doc/
gem build usbkit.gemspec
```

Examples live in `examples/`.

## Contributing

Bug reports and pull requests are welcome. Keep changes covered by tests and update the README and changelog when behavior changes.

## License

Released under the MIT License. See `LICENSE.txt`.
