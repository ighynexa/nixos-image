{ pkgs, modulesPath, areofyl-fetch-src, ... }:
let
  librewolf = import ./librewolf.nix { inherit pkgs; };
  areofyl-fetch = pkgs.stdenv.mkDerivation {
    pname = "areofyl-fetch";
    version = "main";
    src = areofyl-fetch-src;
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
  nixpkgs.config.permittedInsecurePackages = [
    "librewolf-bin-${librewolf.version}"
    "librewolf-bin-unwrapped-${librewolf.version}"
  ];
  networking.networkmanager.enable = true;

  users.users.harshit = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "audio" "video" ];
    initialPassword = "changeme";
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  programs.hyprland.enable = true;
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono noto-fonts ];

  environment.systemPackages = (with pkgs; [
    rofi waybar xfce.thunar swaynotificationcenter wallust
    swww kitty tmux neovim git
    fastfetch cava pavucontrol mpv spotify
    openssh sshfs tigervnc wayvnc
  ]) ++ [ areofyl-fetch librewolf ];
}
