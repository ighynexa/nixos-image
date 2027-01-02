# Written for the QEMU disk image built from this repo
{ lib, modulesPath, ... }:
{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";

  # virtio, SATA/IDE, NVMe, CD and USB disks and input
  boot.initrd.availableKernelModules = [
    "virtio_pci" "virtio_blk" "virtio_scsi" "virtio_mmio" "ahci"
    "sd_mod" "sr_mod" "nvme" "xhci_pci" "usbhid" "usb_storage"
  ];
  hardware.graphics.enable = true;

  fileSystems."/" = {
    device = lib.mkDefault "/dev/disk/by-label/nixos";
    fsType = lib.mkDefault "ext4";
    autoResize = true;
  };
  boot.growPartition = true;
  # arm64 machines boot through UEFI
  fileSystems."/boot" = lib.mkDefault {
    device = "/dev/disk/by-label/ESP";
    fsType = "vfat";
  };
  boot.loader.grub = {
    device = lib.mkForce "nodev";
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  boot.kernelParams = [
    "systemd.default_device_timeout_sec=1800" "udev.event_timeout=600" "nowatchdog"
    "console=ttyAMA0,115200" "console=tty0"
  ];
}
