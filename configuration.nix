{ pkgs, modulesPath, ... }:
let
  # areofyl/fetch is not assumed to be in 25.11, so build it from source
  areofyl-fetch = pkgs.stdenv.mkDerivation {
    pname = "areofyl-fetch";
    version = "main";
    src = builtins.fetchTarball "https://github.com/areofyl/fetch/archive/main.tar.gz";
    buildPhase = "make";
    installPhase = "make install PREFIX=$out";
  };
in
{
  imports = [ (modulesPath + "/profiles/qemu-guest.nix") ];
  system.stateVersion = "25.11";

  # Boot settings that got this VM working
  boot.initrd.systemd.enable = false;
  boot.growPartition = true;
  boot.kernelParams = [ "nowatchdog" "boot.shell_on_fail" "console=ttyS0,115200" "console=tty0" ];
  documentation.enable = false;

  nixpkgs.config.allowUnfree = true; # needed for Spotify
  networking.networkmanager.enable = true;

  users.users.harshit = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "audio" "video" ];
    initialPassword = "changeme";
  };

  # Desktop: boot into the graphical target so SDDM starts automatically
  systemd.defaultUnit = pkgs.lib.mkForce "graphical.target";
  programs.hyprland.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # Sound
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono noto-fonts ];

  environment.systemPackages = (with pkgs; [
    waybar swww swaynotificationcenter wallust
    kitty tmux neovim git
    fastfetch cava pavucontrol mpv spotify
  ]) ++ [ areofyl-fetch ];
}
