# Changelog

## [0.1.0] - 2026-03-26

### Added

- WebUSB-inspired Ruby API with `Context`, `Device`, descriptor objects, and transfer result objects
- `usb-ruby` backend with request type mapping and descriptor normalization
- Linux `usbfs` fallback backend with sysfs enumeration and ioctl-based operations
- Device filtering, blocked-class handling, and hotplug monitoring
- Thread-based async wrapper with `Future`
- Examples, README, and RSpec coverage for the public surface
