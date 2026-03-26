# frozen_string_literal: true

require "tmpdir"
require "usbkit/backend/usbfs"

RSpec.describe UsbKit::Backend::Usbfs, :real_backend do
  let(:io_handle) { instance_double(File, ioctl: 0, read: "data", close: nil) }
  let(:file_class) { class_double(File, open: io_handle) }

  it "enumerates devices from sysfs" do
    Dir.mktmpdir do |dir|
      device_dir = File.join(dir, "1-1")
      Dir.mkdir(device_dir)
      File.write(File.join(device_dir, "idVendor"), "1234\n")
      File.write(File.join(device_dir, "idProduct"), "5678\n")
      File.write(File.join(device_dir, "bDeviceClass"), "02\n")
      File.write(File.join(device_dir, "bDeviceSubClass"), "01\n")
      File.write(File.join(device_dir, "bDeviceProtocol"), "01\n")
      File.write(File.join(device_dir, "bcdDevice"), "0210\n")
      File.write(File.join(device_dir, "version"), "2.0\n")
      File.write(File.join(device_dir, "manufacturer"), "UsbKit\n")
      File.write(File.join(device_dir, "product"), "Demo Device\n")
      File.write(File.join(device_dir, "serial"), "ABC123\n")
      File.write(File.join(device_dir, "busnum"), "1\n")
      File.write(File.join(device_dir, "devnum"), "2\n")

      reader = UsbKit::Backend::Usbfs::SysfsReader.new(sysfs_path: dir)
      devices = reader.enumerate

      expect(devices.first[:vendor_id]).to eq(0x1234)
      expect(devices.first[:raw_device][:dev_path]).to eq("/dev/bus/usb/001/002")
    end
  end

  subject(:backend) { described_class.new(file_class: file_class, linux: true) }

  it "opens a device path" do
    handle = backend.open_device(dev_path: "/dev/bus/usb/001/002")

    expect(handle).to eq(io_handle)
    expect(file_class).to have_received(:open).with("/dev/bus/usb/001/002", "rb+")
  end

  it "maps missing device errors" do
    allow(file_class).to receive(:open).and_raise(Errno::ENOENT)

    expect do
      backend.open_device(dev_path: "/missing")
    end.to raise_error(UsbKit::DeviceNotFoundError)
  end

  it "rejects non-linux initialization" do
    expect do
      described_class.new(linux: false)
    end.to raise_error(UsbKit::BackendNotAvailableError)
  end

  it "delegates ioctl-based operations" do
    backend.set_configuration(io_handle, 1)
    backend.claim_interface(io_handle, 0)
    backend.release_interface(io_handle, 0)
    backend.set_alternate_interface(io_handle, 0, 1)
    backend.clear_halt(io_handle, 0x81)
    backend.reset_device(io_handle)

    expect(io_handle).to have_received(:ioctl).at_least(:once)
  end

  it "performs control transfer in" do
    result = backend.control_transfer_in(
      io_handle,
      { request_type: :vendor, recipient: :device, request: 1, value: 2, index: 3 },
      4
    )

    expect(result).to eq(status: :ok, data: "data")
  end

  it "performs bulk transfer out" do
    result = backend.bulk_transfer_out(io_handle, 1, "abc", timeout: 50)

    expect(result).to eq(status: :ok, bytes_written: 3)
  end

  it "raises for unimplemented isochronous transfers" do
    expect do
      backend.isochronous_transfer_in(io_handle, 1, [8])
    end.to raise_error(NotImplementedError)
  end
end
