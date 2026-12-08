{
  config,
  pkgs,
  lib,
  ...
}:

let
  # ============================================================
  # AppImage definitions
  # ============================================================

  appimages = {
    xodus-nexus = {
      version = "0.3.10";
      url = "https://github.com/domsvoboda/xodus-nexus/releases/download/v0.3.10/Xodus-Nexus-0.3.10-x86_64.AppImage";
      hash = "sha256-jIJUUfo4xuz5bHhka4ZQIZ1IVLPDXyScgGzqeyVTvSU=";
    };

    # horizon-launcher = {
    #   version = "0.2.58";
    #   url = "https://github.com/horizon-rust/horizon/releases/download/launcher%400.2.58/horizon-launcher-linux-x86_64.AppImage";
    #   hash = "sha256-DUBAsIt3JAz9ypUQeLkpUNAHqRNUxau1tvHpk5qjoBE=";
    #   desktop = true;
    #   extraPkgs =
    #     p: with p; [
    #       jdk25
    #       vulkan-loader
    #       libxkbcommon
    #       wayland
    #     ];
    # };

    heronite = {
      version = "2.0.0";
      url = "https://github.com/RafaelGoulartB/Heronite/releases/download/v2.0.0/Heronite-x86_64.AppImage";
      hash = "sha256-Xv5aB1VCDAaqkGLqRnaaB18yGEnUKBVDsXmJfz1zM30=";
      icon = true;
      extraPkgs =
        p: with p; [
          vulkan-loader
          libxkbcommon
          wayland
        ];
    };
  };

  # ============================================================
  # Build AppImages
  # ============================================================

  appimagePackages = lib.mapAttrsToList (
    name: app:
    let
      src = pkgs.fetchurl { inherit (app) url hash; };
      extracted = pkgs.appimageTools.extract {
        pname = name;
        inherit (app) version;
        inherit src;
      };
    in
    pkgs.appimageTools.wrapType2 {
      pname = name;
      inherit (app) version;
      inherit src;
      extraPkgs = app.extraPkgs or (_: [ ]);
      extraInstallCommands =
        lib.optionalString (app.desktop or false) ''
          mkdir -p $out/share/applications $out/share/icons
          cp ${extracted}/*.desktop $out/share/applications/
          cp -r ${extracted}/usr/share/icons/. $out/share/icons/
        ''
        + lib.optionalString (app.icon or false) ''
          mkdir -p $out/share/pixmaps
          icon=$(find -L ${extracted} -type f \( -name '*.png' -o -name '*.svg' \) | sort | tail -n1)
          if [ -n "$icon" ]; then
            cp "$icon" "$out/share/pixmaps/${name}.''${icon##*.}"
          fi
        '';
    }
  ) appimages;

  # ============================================================
  # Desktop entries (for AppImages without a bundled .desktop file)
  # ============================================================

  heroniteDesktop = pkgs.makeDesktopItem {
    name = "heronite";
    desktopName = "Heronite";
    comment = "Game launcher";
    exec = "heronite";
    icon = "heronite";
    categories = [ "Game" ];
  };
in
{
  home.packages = appimagePackages ++ [ heroniteDesktop ];
}
