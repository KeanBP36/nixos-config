{
  config,
  lib,
  pkgs,
  ...
}:

{
  nixpkgs.overlays = [
    (final: prev: {
      easyanticheat_eos = final.stdenv.mkDerivation (finalAttrs: {
        pname = "easyanticheat_eos";
        version = "0-unstable-2026-12-03";

        src = final.fetchurl {
          url = "https://modules-cdn.eac-prod.on.epicgames.com/service/linux_x64/easyanticheat_eos_setup";
          hash = "sha256-98oWSxibiBl+2KcEG65UMQ9R2FntJoU8g3A+G+jUWAw=";
        };

        dontUnpack = true;
        nativeBuildInputs = [ final.autoPatchelfHook ];

        buildInputs = [
          (final.lib.getLib final.systemdMinimal)
          final.libgcc
        ];

        installPhase = ''
          runHook preInstall
          install -Dm555 ${finalAttrs.src} $out/bin/easyanticheat_eos
          runHook postInstall
        '';

        meta = {
          description = "Easy Anti-Cheat EOS Linux service";
          homepage = "https://easy.ac";
          license = final.lib.licenses.unfree;
          mainProgram = "easyanticheat_eos";
          platforms = [ "x86_64-linux" ];
        };
      });
    })
  ];

  specialisation.eac.configuration = lib.mkIf (config.eacnix.enable or false) {
    boot.kernelParams = [
      "sysctl.kernel.kexec_load_disabled=1"
    ];
    environment.systemPackages = [ pkgs.easyanticheat_eos ];

    systemd.sockets.easyanticheat_eos = {
      description = "Easy Anti-Cheat EOS socket";
      documentation = [ "https://easy.ac" ];
      socketConfig.ListenSequentialPacket = "@easyanticheat_eos";
      wantedBy = [ "sockets.target" ];
      upheldBy = [ "sockets.target" ];
    };

    systemd.services.easyanticheat_eos = {
      description = "Easy Anti-Cheat EOS";
      documentation = [ "https://easy.ac" ];
      requires = [ "easyanticheat_eos.socket" ];
      startLimitIntervalSec = 10;
      startLimitBurst = 20;
      environment.EAC_MODE_SERVICE = "1";

      serviceConfig = {
        ExecStart = lib.getExe pkgs.easyanticheat_eos;
        Type = "notify";
        NotifyAccess = "main";
        NonBlocking = true;
        TimeoutStartSec = 10;
        StateDirectory = "easyanticheat_eos";
      };
    };
  };
}
