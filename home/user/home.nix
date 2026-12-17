{
  config,
  pkgs,
  inputs,
  unstable,
  username,
  ...
}:
{
  imports = [
    ./bash.nix
    ./coding.nix
    ../../modules/distrobox.nix
    ../../modules/appimage.nix
    ./mango.nix
    ./emacs.nix
  ];

  # ─────────────────────────────────────────────
  # Home
  # ─────────────────────────────────────────────

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.05";

  # ─────────────────────────────────────────────
  # Environment
  # ─────────────────────────────────────────────

  home.sessionVariables = {
    XDG_DATA_DIRS = "/home/${username}/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share";
  };

  # ─────────────────────────────────────────────
  # Packages
  # ─────────────────────────────────────────────

  programs.obs-studio.enable = true;

  programs.kitty = {
    enable = true;
    extraConfig = builtins.readFile ../../configs/kitty/kitty.conf;
  };

  home.packages = with pkgs; [
    # Terminals and editors
    kitty
    fastfetch
    ghostty
    zoxide

    # Communication and collaboration
    discord
    thunderbird
    zapzap

    # Web browsing
    #qutebrowser
    #helium as flake
    #librewolf and flatpak

    # File management and archives
    kdePackages.dolphin
    ranger
    xarchiver

    # Desktop workflow
    playerctl
    cliphist
    flameshot
    gthumb

    # Audio, music and sound
    cava

    # Downloads and file transfer
    qbittorrent
    varia
    aria2
    rclone
    localsend
    rpi-imager

    # Password management and privacy
    bitwarden-desktop
    pkgs.john
    pkgs.crunch
    (pkgs.callPackage ../../packages/cupp { })

    # Development and technical utilities
    openrgb
    pear-desktop
    sl

    # Media utilities
    ffmpeg
    ffmpegthumbnailer

    # Fonts
    nerd-fonts.symbols-only

    prism
    pkgs.libation
  ];

  # Nvim
  home.file = {
    ".config/nvim/init.lua".source = ../../configs/nvim/init.lua;
    ".config/nvim/lua".source = ../../configs/nvim/lua;

    ".config/nvim/lazy-lock.json".source = ../../configs/nvim/lazy-lock.json;

    # Hyprland
    ".config/hypr/hyprland.lua" = {
      source = ../../configs/hypr/hyprland.lua;
      force = true;
    };

    ".config/hypr/hyprtoolkit.conf".source = ../../configs/hypr/hyprtoolkit.conf;

    ".config/hypr/hyprlock.conf".source = ../../configs/hyprlock/hyprlock.conf;

    # Quickshell
    ".config/quickshell/bar" = {
      source = ../../configs/quickshell/bar;
      recursive = true;
      force = true;
    };
    # Quickshell wallpaper picker
    ".config/quickshell/wallpaper" = {
      source = ../../configs/quickshell/wallpaper;
      recursive = true;
      force = true;
    };

    # Matugen
    ".config/matugen/config.toml".source = ../../configs/matugen/config.toml;

    ".config/matugen/templates/colors.json".source = ../../configs/matugen/templates/colors.json;

    # Fastfetch
  };

  # ─────────────────────────────────────────────
  # Zsh
  # ─────────────────────────────────────────────

  home.file.".zshrc".source = ../../configs/zsh/zshrc;

  programs.zsh = {
    enable = true;

    autosuggestion = {
      enable = true;
      strategy = [
        "history"
        "completion"
      ];
      highlight = "fg=244";
    };
  };

  # ─────────────────────────────────────────────
  # Other application configs
  # ─────────────────────────────────────────────

  xdg.configFile."btop/btop.conf" = {
    source = ../../configs/btop/btop.conf;
    force = true;
  };

  xdg.configFile."rofi/config.rasi".source = ../../configs/rofi/config.rasi;

  xdg.configFile."mako/config" = {
    source = ../../configs/mako/config;
    force = true;
  };

  xdg.desktopEntries.xodus-nexus = {
    name = "Xodus Nexus";
    comment = "Your PC games, brought together";
    exec = "xodus-nexus";
    terminal = false;
    categories = [ "Game" ];
  };

  # ─────────────────────────────────────────────
  # Dark mode — GTK + Qt
  # ─────────────────────────────────────────────

  gtk = {
    enable = true;
    colorScheme = "dark";

    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };

    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "Adwaita-dark";
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk";
    style.name = "kvantum";
  };

  # ─────────────────────────────────────────────
  # Catppuccin
  # ─────────────────────────────────────────────

  catppuccin = {
    enable = true;
    autoEnable = true;

    flavor = "mocha";
    accent = "blue";

    kitty.enable = false;
    nvim.enable = false;

    vscode.profiles.default.enable = false;

  };
}
