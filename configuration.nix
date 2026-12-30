{ pkgs, modulesPath, ... }:
{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];
  system.stateVersion = "25.11";
  boot.initrd.systemd.enable = false;
  boot.growPartition = true;
  boot.kernelParams = [ "systemd.default_device_timeout_sec=1800" "nowatchdog" "boot.shell_on_fail" "console=ttyS0,115200" "console=tty0" ];
  documentation.enable = false;
  users.users.harshit = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "changeme";
  };
  environment.systemPackages = [ pkgs.git pkgs.vim ];
}