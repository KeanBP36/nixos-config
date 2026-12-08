{
  config,
  pkgs,
  lib,
  username,
  unstable,
  ...
}:

{
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
    sortKey = "nixos";
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelModules = [
    "kvm-amd"
    "nct6775"
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;

  networking.networkmanager.enable = true;
  networking.nameservers = [
    "1.1.1.1"
  ];

  networking.firewall = {
    allowedTCPPorts = [ 53317 ];
    allowedUDPPorts = [ 53317 ];
  };

  networking.interfaces.enp3s0.wakeOnLan.enable = true;

  # Allow your user account to run snapper commands without password prompts (via polkit)
  security.polkit.enable = true;
  # KDE Polkit authentication agent for Mango WM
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

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.blueman.enable = true;

  time.timeZone = "Africa/Johannesburg";
  i18n.defaultLocale = "en_ZA.UTF-8";

  services.xserver.xkb = {
    layout = "za";
    variant = "";
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  programs.mango = {
    enable = true;
    addLoginEntry = true;
  };

  security.pam.services.hyprlock = { };

  programs.zsh.enable = true;
  # users.defaultUserShell = pkgs.zsh;

  services.greetd = {
    enable = true;

    settings.default_session = {
      command = ''
        ${pkgs.tuigreet}/bin/tuigreet \
          --time \
          --remember \
          --remember-user-session
      '';

      user = "greeter";
    };
  };
  services.pulseaudio.enable = false;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;

    alsa = {
      enable = true;
      support32Bit = true;
    };

    pulse.enable = true;
  };

  environment.variables = {
    EDITOR = "nvim";
    SUDO_EDITOR = "nvim";
    QML_IMPORT_PATH = "${pkgs.qt6.qt5compat}/lib/qt-6/qml";
  };

  # Virtualization: QEMU/KVM and libvirt
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  # virtualisation.virtualbox.host.enable = true;
  # users.extraGroups.vboxusers.members = [ username ];

  # Mullvad VPN
  services.mullvad-vpn = {
    enable = true;
    package = unstable.mullvad;
  };
  services.tailscale = {
    enable = true;
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # KDE Wallet for Secret Service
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

  programs.ssh.startAgent = true;

  programs.kdeconnect.enable = true;

  services.vice.enable = true;
  services.hardware.openrgb.enable = true;
  services.udisks2.enable = true;
  services.printing.enable = true;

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

  environment.systemPackages = with pkgs; [
    flatpak
    bubblewrap
    git
    gh
    podman
    docker
    unzip
    _7zz
    zip
    wget
    tree
    btop
    nvtopPackages.full
    mpvpaper
    gcc
    wlr-randr
    trayscale
    # Fonts
    nerd-fonts.symbols-only
    ncdu
    czkawka
    phoronix-test-suite
    hardinfo2
    geekbench_6

    quickshell
    mako
    hyprlock
    hypridle
    bibata-cursors
    wl-clipboard
    grim
    slurp
    libnotify
    rofi
    pavucontrol
    networkmanagerapplet
    parted
    ntfs3g
    kdePackages.kwallet
    kdePackages.kwalletmanager
    awww
    qt6.qt5compat
    mutagen

    btrfs-assistant
    btrfs-progs
    snapper
    snapper-gui
    kdePackages.polkit-kde-agent-1
    wezterm

    unstable.mullvad-vpn
  ];

  services.snapper = {
    snapshotRootOnBoot = false;
    cleanupInterval = "1d";
  };

  programs.bash.enable = true;

  services.lact.enable = true;

  system.stateVersion = "26.05";

  users.groups.uinput = { };

  services.udev.extraRules = ''
    KERNEL=="uinput", GROUP="uinput", MODE="0660"
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa60", TAG+="uaccess", MODE="0660"
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1d57", ATTRS{idProduct}=="fa61", TAG+="uaccess", MODE="0660"
  '';

  virtualisation.podman.enable = true;

  virtualisation.containers.registries.settings = {
    registries = {
      search = [
        "docker.io"
      ];
    };
  };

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

  # Remove unused Flatpak runtimes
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
