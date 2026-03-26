# frozen_string_literal: true

begin
  require "simplecov"
  SimpleCov.start do
    add_filter "/spec/"
  end
rescue LoadError
  nil
end

require "usbkit"

Dir[File.join(__dir__, "support/**/*.rb")].sort.each { |file| require file }

RSpec.configure do |config|
  config.example_status_persistence_file_path = ".rspec_status"
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.before(:each) do |example|
    UsbKit.instance_variable_set(:@config, UsbKit::GemConfiguration.new)
    UsbKit.reset_backend!
    next if example.metadata[:real_backend]

    backend = instance_double(UsbKit::Backend::Base)
    allow(UsbKit).to receive(:backend).and_return(backend)
    example.metadata[:mock_backend] = backend
  end

  config.after(:each) do
    UsbKit.reset_backend!
  end
end
