# frozen_string_literal: true

RSpec.describe UsbKit, :real_backend do
  around do |example|
    original_config = described_class.instance_variable_get(:@config)
    original_backend = described_class.instance_variable_get(:@backend)
    example.run
    described_class.instance_variable_set(:@config, original_config)
    described_class.instance_variable_set(:@backend, original_backend)
  end

  it "yields the gem configuration" do
    yielded = nil

    described_class.configure do |config|
      yielded = config
      config.backend = :usb_ruby
    end

    expect(yielded).to be_a(UsbKit::GemConfiguration)
    expect(described_class.config.backend).to eq(:usb_ruby)
  end

  it "returns an enumerator without a block" do
    expect(described_class.configure).to be_a(Enumerator)
  end

  it "creates contexts" do
    backend = instance_double(UsbKit::Backend::Base)
    allow(described_class).to receive(:backend).and_return(backend)

    expect(described_class.context).to be_a(UsbKit::Context)
  end

  it "resolves the usb_ruby backend when configured explicitly" do
    backend = instance_double(UsbKit::Backend::UsbRuby)
    described_class.config.backend = :usb_ruby
    allow(described_class).to receive(:require_relative).with("usbkit/backend/usb_ruby")
    allow(UsbKit::Backend::UsbRuby).to receive(:new).and_return(backend)

    expect(described_class.backend).to eq(backend)
  end

  it "raises when the requested usb_ruby backend is unavailable" do
    described_class.config.backend = :usb_ruby
    allow(described_class).to receive(:require_relative).with("usbkit/backend/usb_ruby").and_raise(LoadError)

    expect do
      described_class.backend
    end.to raise_error(UsbKit::BackendNotAvailableError)
  end

  it "prefers usb_ruby over usbfs in auto mode" do
    usb_ruby_backend = instance_double(UsbKit::Backend::UsbRuby)
    described_class.config.backend = :auto
    allow(described_class).to receive(:require_relative).with("usbkit/backend/usb_ruby")
    allow(UsbKit::Backend::UsbRuby).to receive(:new).and_return(usb_ruby_backend)

    expect(described_class.backend).to eq(usb_ruby_backend)
  end

  it "falls back to usbfs in auto mode on Linux" do
    usbfs_backend = instance_double(UsbKit::Backend::Usbfs)
    described_class.config.backend = :auto
    stub_const("RUBY_PLATFORM", "linux")
    allow(described_class).to receive(:require_relative).with("usbkit/backend/usb_ruby").and_raise(LoadError)
    allow(described_class).to receive(:require_relative).with("usbkit/backend/usbfs")
    allow(UsbKit::Backend::Usbfs).to receive(:new).and_return(usbfs_backend)

    expect(described_class.backend).to eq(usbfs_backend)
  end

  it "raises on unknown backends" do
    described_class.config.backend = :mystery

    expect do
      described_class.backend
    end.to raise_error(ArgumentError, /Unknown backend/)
  end

  it "clears memoized backends" do
    described_class.instance_variable_set(:@backend, :memoized)

    described_class.reset_backend!

    expect(described_class.instance_variable_get(:@backend)).to be_nil
  end
end
