{ pkgs, lib, flakeSource, dotfiles, ... }:
{
  imports = [ ./hardware-configuration.nix ./desktop.nix ];

  system.stateVersion = "26.11";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Temporary public password: change it
  users.users.root.initialPassword = "changeme";

  # Home Manager: add home-manager.users.<yourname> after creating your user
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  environment.systemPackages = [ pkgs.home-manager ];

  # Sound (starts for normal users, not for root)
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Put an editable copy of this config in /etc/nixos on first boot
  system.activationScripts.copyNixosConfig = ''
    if [ ! -e /etc/nixos/flake.nix ]; then
      mkdir -p /etc/nixos
      cp ${flakeSource}/{flake.nix,flake.lock,configuration.nix,hardware-configuration.nix,desktop.nix,home.nix,hyprland.lua} /etc/nixos/
      chmod u+w /etc/nixos/*
    fi
  '';
}
