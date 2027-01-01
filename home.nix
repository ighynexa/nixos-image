# Adapted from https://github.com/x34-dzt/dotfiles
{ pkgs, lib, dotfiles, ... }:
let
  # Drop Nvidia settings, dunst (swaync does that job), laptop monitor
  # settings, and syntax that current Hyprland no longer accepts
  drop = [ "nvidia" "NVIDIA" "GBM_BACKEND" "dunst" "windowrulev2" "workspace_swipe" "gestures {" "SUPER_SHIFT" ];
  keep = line: !(lib.any (w: lib.hasInfix w line) drop);
  lines = lib.splitString "\n" (builtins.readFile "${dotfiles}/hyprland/hyprland.conf");
  noGestures = lib.replaceStrings [ "gestures {\n    workspace_swipe = true \n}" ] [ "" ]
    (lib.concatStringsSep "\n" lines);
  hyprConf = lib.replaceStrings [ "auto@144,1.25" ] [ "auto,1" ]
    (lib.concatStringsSep "\n" (lib.filter keep (lib.splitString "\n" noGestures)));
in
{
  imports = [
    "${dotfiles}/home-manager/programs/shell/alacritty.nix"
    "${dotfiles}/home-manager/programs/shell/starship.nix"
    "${dotfiles}/home-manager/programs/modules/cursor.nix"
  ];
  home.stateVersion = "26.11";

  # The author's zsh file uses an option that no longer exists
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history.size = 10000;
    shellAliases = {
      cls = "clear"; tmux = "tmux -u"; nv = "nvim ."; wpset = "swww img";
      gp = "git push"; gc = "git commit"; gl = "git pull"; gm = "git merge"; ga = "git add";
    };
  };

  home.packages = with pkgs; [
    waybar rofi swaynotificationcenter libnotify hyprpaper hyprlock hyprshot
    pavucontrol cava playerctl brightnessctl wl-clipboard thunar
    neovim git gcc gnumake unzip wget ripgrep fd fzf lazygit nodejs
    tmux fastfetch btop htop tree
  ];

  xdg.configFile = {
    "hypr/hyprland.conf".text = hyprConf;
    "hypr/hyprpaper.conf".text = ''
      splash = false
      wallpaper {
          monitor =
          path = ~/Downloads/kita.png
      }
    '';
    "waybar/config.jsonc".source = "${dotfiles}/waybar/config.jsonc";
    "waybar/style.css".source = "${dotfiles}/waybar/style.css";
  };
  home.file."Downloads/kita.png".source = "${dotfiles}/wallpapers/kita.png";

  # Neovim needs a writable config. The two activity-reporting plugins are removed.
  home.activation.nvim = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "$HOME/.config/nvim" ]; then
      run mkdir -p "$HOME/.config"
      run cp -r ${dotfiles}/nvim "$HOME/.config/nvim"
      run chmod -R u+w "$HOME/.config/nvim"
      run rm "$HOME/.config/nvim/lua/plugins/discord.lua" "$HOME/.config/nvim/lua/plugins/are-you-locked-in.lua"
    fi
  '';
}
