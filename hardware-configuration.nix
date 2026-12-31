# Written for the QEMU disk image built from this repo
{ lib, modulesPath, ... }:
{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  # virtio, SATA/IDE, NVMe, CD and USB disks and input
  boot.initrd.availableKernelModules = [
    "virtio_pci" "virtio_blk" "virtio_scsi" "ahci" "ata_piix"
    "sd_mod" "sr_mod" "nvme" "xhci_pci" "usbhid" "usb_storage"
  ];
  hardware.graphics.enable = true;

  fileSystems."/" = {
    device = lib.mkDefault "/dev/disk/by-label/nixos";
    fsType = lib.mkDefault "ext4";
    autoResize = true;
  };
  boot.growPartition = true;
  boot.loader.grub.device = lib.mkDefault "/dev/vda";

  boot.kernelParams = [
    "systemd.default_device_timeout_sec=1800" "nowatchdog"
    "console=ttyS0,115200" "console=tty0"
  ];
}
