# frozen_string_literal: true

require_relative "lib/usbkit/version"

Gem::Specification.new do |spec|
  spec.name = "usbkit"
  spec.version = UsbKit::VERSION
  spec.authors = ["UsbKit Contributors"]
  spec.summary = "Ruby implementation of the WebUSB API for cross-platform USB access"
  spec.description = "UsbKit provides a WebUSB API-compatible interface for communicating " \
                     "with USB devices from Ruby using usb-ruby with a Linux usbfs fallback."
  spec.homepage = "https://github.com/usbkit-rb/usbkit"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir["lib/**/*", "LICENSE.txt", "README.md", "CHANGELOG.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "usb-ruby"

  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.12"
  spec.add_development_dependency "rubocop", "~> 1.50"
  spec.add_development_dependency "simplecov", "~> 0.22"
  spec.add_development_dependency "yard", "~> 0.9"
end
