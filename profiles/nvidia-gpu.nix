{
  config,
  pkgs,
  unstable,
  ...
}:

{
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.nvidia = {
    package = (unstable.linuxPackagesFor config.boot.kernelPackages.kernel).nvidiaPackages.stable;

    open = true;
    modesetting.enable = true;
    nvidiaSettings = true;

    # For suspend/resume reliability, not FPS
    powerManagement.enable = true;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = [ pkgs.mangohud ];

  # Read by GE-Proton; upgrades DLSS in supported games
  environment.sessionVariables.PROTON_DLSS_UPGRADE = "1";
}
