{ pkgs, ... }:

{
  services.flatpak.enable = true;

  systemd.services.flatpak-flathub = {
    description = "Add Flathub Flatpak remote";
    wantedBy = [ "multi-user.target" ];
    after = [ "flatpak.service" ];
    serviceConfig.Type = "oneshot";

    script = ''
      sleep 15

      ${pkgs.flatpak}/bin/flatpak remote-add --if-not-exists \
        flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    '';
  };

  systemd.services.flatpak-flatpark = {
    description = "Add FlatPark Flatpak remote";
    wantedBy = [ "multi-user.target" ];
    after = [ "flatpak.service" ];
    serviceConfig.Type = "oneshot";

    script = ''
      sleep 15

      ${pkgs.flatpak}/bin/flatpak remote-add --if-not-exists \
        flatpark https://dl.flatpark.org/flatpark.flatpakrepo
    '';
  };

  systemd.services.flatpak-apps = {
    description = "Install configured Flatpak applications";
    wantedBy = [ "multi-user.target" ];

    after = [
      "flatpak-flathub.service"
      "flatpak-flatpark.service"
    ];

    requires = [
      "flatpak-flathub.service"
      "flatpak-flatpark.service"
    ];

    serviceConfig.Type = "oneshot";

    script = ''
      set -e

      install_app() {
        app="$1"

        if ${pkgs.flatpak}/bin/flatpak install -y --noninteractive flathub "$app"; then
          echo "Installed $app from Flathub"
        else
          echo "Flathub failed for $app; trying FlatPark"

          ${pkgs.flatpak}/bin/flatpak install -y --noninteractive flatpark "$app" \
            || echo "Could not install $app from either remote"
        fi
      }

      for app in \
        io.gitlab.librewolf-community \
        org.kde.kalzium \
        com.stremio.Stremio \
        org.vinegarhq.Sober \
        com.github.tchx84.Flatseal \
        com.heroicgameslauncher.hgl \
        io.github.Soundux \
        org.torproject.torbrowser-launcher \
        com.oppzippy.OpenSCQ30 \
        it.mijorus.gearlever \
        net.lutris.Lutris \
        io.github.aedev.flow.desktop \
        io.missioncenter.MissionCenter \
        com.discordapp.Discord
      do
        install_app "$app"
      done

      # Mortar from developer repository
      ${pkgs.flatpak}/bin/flatpak install -y --noninteractive --system \
        https://mortar.rethunk.tech/packages/flatpak/tech.rethunk.Mortar.flatpakref \
        || echo "Mortar install failed"
    '';
  };
}
