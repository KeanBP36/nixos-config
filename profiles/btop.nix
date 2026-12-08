{ pkgs, ... }:

let
  btopLauncher = pkgs.writeShellScriptBin "btop" ''
    exec /run/wrappers/bin/sudo ${pkgs.coreutils}/bin/env \
          HOME="$HOME" \
          XDG_CONFIG_HOME="$HOME/.config" \
          LD_LIBRARY_PATH="/run/opengl-driver/lib" \
          ${pkgs.btop}/bin/btop "$@"
  '';

  btopDesktop = pkgs.makeDesktopItem {
    name = "btop";
    desktopName = "btop (System Monitor)";
    comment = "System monitor with CPU power monitoring";
    exec = "btop";
    terminal = true;
    categories = [
      "System"
      "Monitor"
    ];
  };

  btopPackage = pkgs.symlinkJoin {
    name = "btop-launcher";
    paths = [
      btopLauncher
      btopDesktop
    ];
  };

in
{
  environment.systemPackages = [
    btopPackage
  ];
}
