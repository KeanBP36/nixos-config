{ pkgs, inputs, ... }:

let
  unstable =
    import (builtins.fetchTarball "https://github.com/NixOS/nixpkgs/archive/nixos-unstable.tar.gz")
      {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
in
{
  programs.gamemode.enable = true;

  programs.steam = {
    enable = true;

    extraCompatPackages = [
      pkgs.proton-ge-bin
      inputs.proton-cachyos.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };

  environment.systemPackages = with pkgs; [
    umu-launcher
    gamemode
    vulkan-tools
    mesa-demos
    mangohud
    gamescope
    protontricks
    winetricks
    prismlauncher
    itch
    unstable.epic-games-launcher
  ];
}
