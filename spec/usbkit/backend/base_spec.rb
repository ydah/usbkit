# frozen_string_literal: true

RSpec.describe UsbKit::Backend::Base do
  subject(:backend) { described_class.new }

  {
    enumerate_devices: { args: [] },
    open_device: { args: [:device] },
    close_device: { args: [:device] },
    set_configuration: { args: [:device, 1] },
    claim_interface: { args: [:device, 0] },
    release_interface: { args: [:device, 0] },
    set_alternate_interface: { args: [:device, 0, 1] },
    control_transfer_in: { args: [:device, {}, 8] },
    control_transfer_out: { args: [:device, {}, "a"] },
    bulk_transfer_in: { args: [:device, 1, 8], kwargs: { timeout: 1 } },
    bulk_transfer_out: { args: [:device, 1, "a"], kwargs: { timeout: 1 } },
    isochronous_transfer_in: { args: [:device, 1, [8]] },
    isochronous_transfer_out: { args: [:device, 1, "a", [8]] },
    clear_halt: { args: [:device, 0x81] },
    reset_device: { args: [:device] },
    get_device_descriptor: { args: [:device] },
    get_configuration_descriptor: { args: [:device, 0] }
  }.each do |method_name, invocation|
    it "requires #{method_name} to be implemented" do
      args = invocation.fetch(:args)
      kwargs = invocation.fetch(:kwargs, {})

      expect do
        backend.public_send(method_name, *args, **kwargs)
      end.to raise_error(NotImplementedError)
    end
  end
end
