{ inputs, ... }:
{
  imports = [
    inputs.eacnix.nixosModules.default
    ../common.nix
    ../../modules/secureboot.nix

    ../../profiles/amd-cpu.nix
    ../../profiles/nvidia-gpu.nix
    ../../profiles/cuda.nix
    ../../profiles/gaming.nix
    ../../profiles/btrfs.nix
    #    ../../profiles/video.nix
    #    ../../profiles/audio.nix
    #    ../../profiles/3D.nix
    ../../profiles/documents.nix
    #    ../../profiles/engineering.nix
    #    ../../profiles/photo.nix
    ../../profiles/game-dev.nix
    ../../profiles/btop.nix

    ../../modules/flatpak.nix
    ../../modules/snap.nix
    ../../modules/webapps.nix
    ../../modules/eac-service.nix
  ];

  nixpkgs.config.nvidia.acceptLicense = true;

  eacnix = {
    enable = true;
    vendor = "bazzite";
    nvidia.enable = true;
    boot.addToBootOrder = true;
  };
}
