{ pkgs, ... }:
{
  system.stateVersion = "25.11";
  boot.initrd.systemd.enable = false;
  boot.growPartition = true;
  boot.kernelParams = [ "systemd.default_device_timeout_sec=1800" "nowatchdog" "boot.shell_on_fail" ];
  documentation.enable = false;
  users.users.harshit = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "changeme";
  };
  environment.systemPackages = [ pkgs.git pkgs.vim ];
}