{ pkgs, librewolf, ... }:
{
  home.username = "harshit";
  home.homeDirectory = "/home/harshit";
  home.stateVersion = "25.11";

  home.packages = with pkgs; [
    wtype
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    settings = {
      "$mod" = "SUPER";
      "$terminal" = "kitty";
      "$menu" = "rofi -show drun";

      monitor = [ ",preferred,auto,1" ];
      exec-once = [
        "waybar"
        "swaync"
        "swww-daemon"
      ];

      bind = [
        "$mod, RETURN, exec, $terminal"
        "$mod, SPACE, exec, $menu"
        "$mod, E, exec, thunar"
        "$mod, N, exec, kitty -e nvim"
        "$mod, B, exec, librewolf"
        "$mod, X, exec, pavucontrol"
        "$mod, Q, killactive"
        "$mod, V, togglefloating"
        "$mod, F, fullscreen"
        "$mod, 1, workspace, 1"
        "$mod, 2, workspace, 2"
        "$mod, 3, workspace, 3"
        "$mod SHIFT, 1, movetoworkspace, 1"
        "$mod SHIFT, 2, movetoworkspace, 2"
        "$mod SHIFT, 3, movetoworkspace, 3"
        "$mod SHIFT, M, exit"
      ];

      general = {
        border_size = 2;
        gaps_in = 5;
        gaps_out = 10;
        "col.active_border" = "rgba(89b4faff)";
        "col.inactive_border" = "rgba(45475aff)";
      };
      decoration.rounding = 8;
      input = {
        kb_layout = "us";
        follow_mouse = 1;
      };
    };
  };

  programs.kitty = {
    enable = true;
    settings = {
      font_family = "JetBrainsMono Nerd Font";
      font_size = 11;
      confirm_os_window_close = 0;
    };
  };

  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    terminal = "kitty";
    extraConfig = {
      modi = "drun,run,window";
      show-icons = true;
      drun-display-format = "{name}";
    };
  };

  programs.waybar = {
    enable = true;
    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 32;
      modules-left = [ "hyprland/workspaces" "hyprland/window" ];
      modules-center = [ "clock" ];
      modules-right = [ "pulseaudio" "network" "battery" "tray" ];
      clock.format = "{:%a %b %d  %H:%M}";
      pulseaudio.format = "{volume}% {icon}";
      network.format-wifi = "{essid} ({signalStrength}%)";
    };
    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font";
        font-size: 12px;
        min-height: 0;
      }
      window#waybar {
        background: rgba(30, 30, 46, 0.94);
        color: #cdd6f4;
      }
      #workspaces button.active {
        color: #89b4fa;
      }
    '';
  };

  services.swaync = {
    enable = true;
    settings = {
      positionX = "right";
      positionY = "top";
      layer = "overlay";
      control-center-width = 500;
      widgets = [ "title" "dnd" "notifications" ];
    };
  };

  programs.tmux = {
    enable = true;
    keyMode = "vi";
    prefix = "C-a";
    mouse = true;
    terminal = "screen-256color";
    extraConfig = ''
      set -g history-limit 10000
      set -g status-style "bg=#1e1e2e,fg=#cdd6f4"
      bind r source-file ~/.config/tmux/tmux.conf \; display "reloaded"
    '';
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withNodeJs = true;
    withPython3 = true;
    plugins = [ pkgs.vimPlugins.lazy-nvim ];
    extraLuaConfig = ''
      vim.g.mapleader = " "
      vim.g.maplocalleader = "\\"
      require("lazy").setup({
        spec = {
          { "LazyVim/LazyVim", import = "lazyvim.plugins" },
          { import = "plugins" },
        },
        defaults = { version = false },
        install = { colorscheme = { "tokyonight", "habamax" } },
        checker = { enabled = false },
      })
    '';
  };
  xdg.configFile."nvim/lua/config/options.lua".text = ''
    vim.opt.number = true
    vim.opt.relativenumber = true
    vim.opt.wrap = false
    vim.opt.scrolloff = 8
  '';
  xdg.configFile."nvim/lua/config/keymaps.lua".text = ''
    vim.keymap.set("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
  '';

  programs.librewolf = {
    enable = true;
    package = librewolf;
    profiles.harshit = {
      id = 0;
      settings = {
        "browser.startup.homepage" = "about:home";
        "privacy.resistFingerprinting" = true;
      };
    };
  };

  xdg.configFile."wallust/wallust.toml".text = ''
    backend = "fastresize"
    color_space = "lab"
    palette = "dark16"
    check_contrast = true
  '';
  xdg.configFile."mpv/mpv.conf".text = ''
    vo=gpu
    hwdec=auto-safe
    save-position-on-quit=yes
  '';
  xdg.configFile."cava/config".text = ''
    [general]
    framerate = 60
    [color]
    gradient = 1
  '';
  xdg.configFile."fastfetch/config.jsonc".text = ''
    {
      "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
      "modules": ["title", "separator", "os", "host", "kernel", "uptime", "de", "wm", "terminal", "cpu", "memory"]
    }
  '';
  xdg.configFile."ssh/config".text = ''
    Host *
      ServerAliveInterval 60
      ServerAliveCountMax 3
      HashKnownHosts yes
      IdentitiesOnly yes
  '';
  xdg.configFile."wayvnc/config".text = ''
    address=127.0.0.1
    port=5900
  '';

  home.file.".config/Thunar/uca.xml".text = ''
    <?xml version="1.0" encoding="UTF-8"?>
    <actions/>
  '';

  programs.home-manager.enable = true;
}
