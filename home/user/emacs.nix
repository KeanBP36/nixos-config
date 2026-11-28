{ config, pkgs, ... }:

{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk;
    extraPackages =
      epkgs: with epkgs; [
      ];
  };

  home.file.".config/emacs".source =
    config.lib.file.mkOutOfStoreSymlink "/etc/nixos-config/configs/emacs";
}
