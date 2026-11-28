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
    hollywood
    pear-desktop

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
    ".config/quickshell/bar/shell.qml" = {
      source = ../../configs/quickshell/bar/shell.qml;
      force = true;
    };

    ".config/quickshell/bar/ControlPanel.qml" = {
      source = ../../configs/quickshell/bar/ControlPanel.qml;
      force = true;
    };

    ".config/quickshell/bar/AudioPanel.qml" = {
      source = ../../configs/quickshell/bar/AudioPanel.qml;
      force = true;
    };

    ".config/quickshell/bar/NetworkPanel.qml" = {
      source = ../../configs/quickshell/bar/NetworkPanel.qml;
      force = true;
    };

    ".config/quickshell/bar/BluetoothPanel.qml" = {
      source = ../../configs/quickshell/bar/BluetoothPanel.qml;
      force = true;
    };

    ".config/quickshell/bar/MatugenPalette.qml" = {
      source = ../../configs/quickshell/bar/MatugenPalette.qml;
      force = true;
    };

    ".config/quickshell/bar/NotificationPanel.qml" = {
      source = ../../configs/quickshell/bar/NotificationPanel.qml;
      force = true;
    };

    ".config/quickshell/bar/NotificationCard.qml" = {
      source = ../../configs/quickshell/bar/NotificationCard.qml;
      force = true;
    };

    ".config/quickshell/bar/MusicPanel.qml" = {
      source = ../../configs/quickshell/bar/MusicPanel.qml;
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
  # Qutebrowser
  # ─────────────────────────────────────────────

  xdg.configFile."qutebrowser/config.py".source = ../../configs/qutebrowser/config.py;

  xdg.configFile."qutebrowser/bookmarks/urls" = {
    source = ../../configs/qutebrowser/bookmarks;
    force = true;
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
  # Neovim desktop entry
  # Opens files in Neovim inside Kitty
  # ─────────────────────────────────────────────

  xdg.desktopEntries.nvim = {
    name = "Neovim";
    genericName = "Text Editor";
    comment = "Edit text and code files in Neovim";
    exec = "kitty nvim %F";
    terminal = false;
    categories = [
      "Utility"
      "TextEditor"
    ];

    mimeType = [
      "text/plain"
      "text/markdown"
      "text/x-markdown"
      "text/html"
      "text/css"
      "text/xml"
      "application/xml"
      "application/json"
      "application/javascript"
      "text/javascript"
      "text/x-python"
      "text/x-shellscript"
      "application/x-shellscript"
      "text/x-c"
      "text/x-c++"
      "text/x-csrc"
      "text/x-chdr"
      "text/x-rust"
      "text/x-go"
      "text/x-lua"
      "text/x-nix"
      "application/x-nix"
      "text/x-java"
      "text/x-makefile"
      "text/x-yaml"
      "application/yaml"
      "application/x-yaml"
      "text/x-toml"
      "application/toml"
      "text/x-sql"
      "text/x-php"
      "text/x-perl"
      "text/x-ruby"
      "text/x-scss"
      "text/x-less"
      "application/x-desktop"
      "application/x-zerosize"
    ];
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

  # ─────────────────────────────────────────────
  # Default applications
  # ─────────────────────────────────────────────

  xdg.configFile."mimeapps.list".force = true;

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      # Web browser
      "x-scheme-handler/http" = [ "brave-browser.desktop" ];
      "x-scheme-handler/https" = [ "brave-browser.desktop" ];

      # GitHub Desktop authentication
      "x-scheme-handler/x-github-desktop-dev-auth" = [
        "github-desktop.desktop"
      ];
      "x-scheme-handler/x-github-desktop-auth" = [
        "github-desktop.desktop"
      ];

      # File manager
      "inode/directory" = [ "thunar.desktop" ];

      # Text and code
      "text/plain" = [ "nvim.desktop" ];
      "text/markdown" = [ "nvim.desktop" ];
      "text/x-markdown" = [ "nvim.desktop" ];
      "text/html" = [ "nvim.desktop" ];
      "text/css" = [ "nvim.desktop" ];
      "text/xml" = [ "nvim.desktop" ];
      "application/xml" = [ "nvim.desktop" ];
      "application/json" = [ "nvim.desktop" ];
      "application/javascript" = [ "nvim.desktop" ];
      "text/javascript" = [ "nvim.desktop" ];
      "text/x-python" = [ "nvim.desktop" ];
      "text/x-shellscript" = [ "nvim.desktop" ];
      "application/x-shellscript" = [ "nvim.desktop" ];
      "text/x-c" = [ "nvim.desktop" ];
      "text/x-c++" = [ "nvim.desktop" ];
      "text/x-csrc" = [ "nvim.desktop" ];
      "text/x-chdr" = [ "nvim.desktop" ];
      "text/x-rust" = [ "nvim.desktop" ];
      "text/x-go" = [ "nvim.desktop" ];
      "text/x-lua" = [ "nvim.desktop" ];
      "text/x-nix" = [ "nvim.desktop" ];
      "application/x-nix" = [ "nvim.desktop" ];
      "text/x-java" = [ "nvim.desktop" ];
      "text/x-makefile" = [ "nvim.desktop" ];
      "text/x-yaml" = [ "nvim.desktop" ];
      "application/yaml" = [ "nvim.desktop" ];
      "application/x-yaml" = [ "nvim.desktop" ];
      "text/x-toml" = [ "nvim.desktop" ];
      "application/toml" = [ "nvim.desktop" ];
      "text/x-sql" = [ "nvim.desktop" ];
      "text/x-php" = [ "nvim.desktop" ];
      "text/x-perl" = [ "nvim.desktop" ];
      "text/x-ruby" = [ "nvim.desktop" ];
      "text/x-scss" = [ "nvim.desktop" ];
      "text/x-less" = [ "nvim.desktop" ];
      "application/x-desktop" = [ "nvim.desktop" ];

      # PDFs
      "application/pdf" = [ "onlyoffice-desktopeditors.desktop" ];

      # Images
      "image/jpeg" = [ "org.gnome.gThumb.desktop" ];
      "image/png" = [ "org.gnome.gThumb.desktop" ];
      "image/gif" = [ "org.gnome.gThumb.desktop" ];
      "image/webp" = [ "org.gnome.gThumb.desktop" ];
      "image/tiff" = [ "org.gnome.gThumb.desktop" ];

      # Video
      "video/mp4" = [ "vlc.desktop" ];
      "video/x-matroska" = [ "vlc.desktop" ];
      "video/webm" = [ "vlc.desktop" ];
      "video/x-msvideo" = [ "vlc.desktop" ];

      # Audio
      "audio/mpeg" = [ "vlc.desktop" ];
      "audio/flac" = [ "vlc.desktop" ];
      "audio/ogg" = [ "vlc.desktop" ];
      "audio/wav" = [ "vlc.desktop" ];

      # Torrents
      "application/x-bittorrent" = [
        "org.qbittorrent.qBittorrent.desktop"
      ];

      # Email
      "x-scheme-handler/mailto" = [ "thunderbird.desktop" ];
    };
  };

}
