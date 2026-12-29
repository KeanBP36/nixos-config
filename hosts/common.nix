{
  config,
  pkgs,
  lib,
  username,
  unstable,
  ...
}:

{
  # ==========================================
  # SYSTEM
  # ==========================================

  system.stateVersion = "26.05";

  time.timeZone = "Africa/Johannesburg";

  i18n.defaultLocale = "en_ZA.UTF-8";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  # ==========================================
  # BOOTLOADER & KERNEL
  # ==========================================

  boot.loader = {
    systemd-boot = {
      enable = true;
      graceful = true;
      configurationLimit = 10;
    };

    efi.canTouchEfiVariables = true;
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.extraModulePackages = with config.boot.kernelPackages; [
    zenpower
  ];

  boot.kernelModules = [
    "kvm-amd"
    "nct6775"
    "zenpower"
  ];

  boot.blacklistedKernelModules = [
    "k10temp"
  ];

  # ==========================================
  # NETWORKING
  # ==========================================

  networking = {
    networkmanager.enable = true;

    nameservers = [
      "1.1.1.1"
    ];

    interfaces.enp3s0.wakeOnLan.enable = true;

    firewall = {
      allowedTCPPorts = [ 53317 ];
      allowedUDPPorts = [ 53317 ];
    };
  };

  # ==========================================
  # USERS & PERMISSIONS
  # ==========================================

  users.users.${username} = {
    isNormalUser = true;

    extraGroups = [
      "networkmanager"
      "wheel"
      "uinput"
      "input"
      "libvirtd"
    ];
  };

  users.groups.uinput = { };

  security.polkit.enable = true;

  security.rtkit.enable = true;

  programs.ssh.startAgent = true;

  programs.zsh.enable = true;
  programs.bash.enable = true;

  # ==========================================
  # DISPLAY MANAGER & DESKTOP ENVIRONMENTS
  # ==========================================

  # greetd + tuigreet
  services.greetd = {
    enable = true;

    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-user-session";
      user = "greeter";
    };
  };

  # MangoWC
  programs.mango = {
    enable = true;
    addLoginEntry = true;
  };

  # Hyprland
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  services.xserver.xkb = {
    layout = "za";
    variant = "";
  };

  # ==========================================
  # GRAPHICS & HARDWARE
  # ==========================================

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.lact.enable = true;

  services.hardware.openrgb.enable = true;

  services.udev.extraRules = ''
    KERNEL=="uinput", GROUP="uinput", MODE="0660"

    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa60", TAG+="uaccess", MODE="0660"

    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa61", TAG+="uaccess", MODE="0660"
  '';

  # ==========================================
  # AUDIO
  # ==========================================

  services.pulseaudio.enable = false;

  services.pipewire = {
    enable = true;

    alsa = {
      enable = true;
      support32Bit = true;
    };

    pulse.enable = true;
  };

  # ==========================================
  # BLUETOOTH
  # ==========================================

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.blueman.enable = true;

  # ==========================================
  # POLKIT & AUTHENTICATION
  # ==========================================

  # KDE Polkit authentication agent
  systemd.user.services.polkit-kde-agent = {
    description = "KDE Polkit Authentication Agent";

    wantedBy = [ "graphical-session.target" ];

    serviceConfig = {
      Type = "simple";

      ExecStart = "${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1";

      Restart = "on-failure";
      RestartSec = 3;
    };
  };

  security.pam.services.hyprlock = { };

  # ==========================================
  # KDE WALLET
  # ==========================================

  services.gnome.gnome-keyring.enable = lib.mkForce false;

  services.dbus.packages = [
    pkgs.kdePackages.kwallet
  ];

  xdg.portal.extraPortals = [
    pkgs.kdePackages.kwallet
  ];

  security.pam.services.greetd.kwallet = {
    enable = true;
    forceRun = true;
  };

  # ==========================================
  # DESKTOP SERVICES
  # ==========================================

  programs.kdeconnect.enable = true;

  services.udisks2.enable = true;

  services.printing.enable = true;

  services.vice.enable = true;

  # ==========================================
  # MULTIMEDIA & DESKTOP ENVIRONMENT
  # ==========================================

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # ==========================================
  # VIRTUALISATION
  # ==========================================

  virtualisation = {
    libvirtd.enable = true;

    podman.enable = true;
  };

  programs.virt-manager.enable = true;

  # virtualisation.virtualbox.host.enable = true;
  # users.extraGroups.vboxusers.members = [ username ];

  virtualisation.containers.registries.settings = {
    registries = {
      search = [
        "docker.io"
      ];
    };
  };

  # ==========================================
  # VPN & REMOTE ACCESS
  # ==========================================

  services.mullvad-vpn = {
    enable = true;
    package = unstable.mullvad;
  };

  services.tailscale.enable = true;

  # ==========================================
  # SNAPSHOTS & FILESYSTEM
  # ==========================================

  services.snapper = {
    snapshotRootOnBoot = false;
    cleanupInterval = "1d";
  };

  # ==========================================
  # ENVIRONMENT VARIABLES
  # ==========================================

  environment.variables = {
    EDITOR = "nvim";
    SUDO_EDITOR = "nvim";

    QML_IMPORT_PATH = "${pkgs.qt6.qt5compat}/lib/qt-6/qml";
  };

  # ==========================================
  # SYSTEM PACKAGES
  # ==========================================

  environment.systemPackages = with pkgs; [
    # General utilities
    git
    gh
    wget
    tree
    unzip
    _7zz
    zip
    ncdu
    btop
    neovim
    zinit
    liquidctl
    discord

    # Development
    gcc
    wireguard-tools

    # System monitoring & benchmarking
    nvtopPackages.full
    phoronix-test-suite
    stress-ng
    hardinfo2
    zenmonitor
    lm_sensors

    # Desktop applications
    quickshell
    mpvpaper
    czkawka
    trayscale
    mutagen

    # Wayland utilities
    wlr-randr
    wl-clipboard
    grim
    slurp
    mako
    rofi
    awww

    # Lock screen & idle
    hyprlock
    hypridle

    # Audio
    pavucontrol

    # Networking
    networkmanagerapplet

    # Filesystem & disks
    parted
    ntfs3g
    btrfs-progs
    snapper
    btrfs-assistant
    snapper-gui

    # KDE utilities
    kdePackages.kwallet
    kdePackages.kwalletmanager
    kdePackages.polkit-kde-agent-1

    # Qt
    qt6.qt5compat

    # Input & appearance
    bibata-cursors
    nerd-fonts.symbols-only

    # Containers
    flatpak
    bubblewrap
    podman
    docker
  ];

  programs.coolercontrol.enable = true;

  # ==========================================
  # AUTOMATIC MAINTENANCE
  # ==========================================

  # Nix garbage collection
  nix.gc = {
    automatic = true;
    dates = "every 3 days";
    options = "-d";
  };

  # Nix store optimisation
  nix.optimise = {
    automatic = true;
    dates = [ "every 5 days" ];
  };

  # Journal cleanup
  services.journald.settings.Journal = {
    SystemMaxUse = "200M";
    SystemKeepFree = "500M";
    MaxRetentionSec = "3day";
  };

  # ==========================================
  # FLATPAK CLEANUP
  # ==========================================

  systemd.services.flatpak-cleanup = {
    description = "Remove unused Flatpak runtimes";

    serviceConfig = {
      Type = "oneshot";

      ExecStart = "${pkgs.flatpak}/bin/flatpak uninstall --system --unused --noninteractive";
    };
  };

  systemd.timers.flatpak-cleanup = {
    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnCalendar = "*-*-1,4,7,10,13,16,19,22,25,28,31 04:00:00";
      Persistent = true;
    };
  };
}
