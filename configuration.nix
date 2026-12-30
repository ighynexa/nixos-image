{ pkgs, ... }:
{
  system.stateVersion = "26.11";
  boot.growPartition = true;
  boot.kernelParams = [ "systemd.default_device_timeout_sec=1800" "nowatchdog" ];
  documentation.enable = false;
  users.users.harshit = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "changeme";
  };
  environment.systemPackages = [ pkgs.git pkgs.vim ];
}