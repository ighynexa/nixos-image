{ pkgs, lib, dotfiles, ... }:
{
  users.users.user = {
    isNormalUser = true;
    initialPassword = "changeme";
    extraGroups = [ "wheel" "networkmanager" "audio" "video" "input" ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;
  programs.hyprland = { enable = true; xwayland.enable = true; };
  programs.firefox.enable = true;
  networking.networkmanager.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono nerd-fonts._0xproto nerd-fonts.symbols-only
    noto-fonts noto-fonts-color-emoji font-awesome
  ];

  home-manager.extraSpecialArgs = { inherit dotfiles; };
  home-manager.users.user = import ./home.nix;
  # Slow emulation must not time out the Home Manager setup
  systemd.services.home-manager-user.serviceConfig.TimeoutStartSec = lib.mkForce "infinity";
}
