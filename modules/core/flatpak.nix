{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.cestila;
  hyprlandEnable = cfg.desktop.hyprland.enable;
  timerEnabled = cfg.services.flatpak.enable && cfg.services.flatpak.autoUpdateTimer.enable;
in {
  xdg.portal = {
    enable = true;
    config.common.default = lib.mkDefault "*";
    extraPortals =
      if hyprlandEnable
      then []
      else [pkgs.xdg-desktop-portal-gtk];
    configPackages =
      if hyprlandEnable
      then []
      else [];
  };

  services.flatpak = {
    enable = cfg.services.flatpak.enable;

    packages =
      lib.optional cfg.bundles.comms.whatsapp.enable "com.rtosta.zapzap"
      ++ lib.optional cfg.bundles.comms.telegram.enable "org.telegram.desktop"
      ++ lib.optional (cfg.bundles.devops.gui.enable && cfg.bundles.devops.freelens) "app.freelens.Freelens"
      ++ cfg.services.flatpak.packages;

    # Decoupled from nixos-rebuild activation by default so rebuilds stay fast and offline-safe
    update.onActivation = cfg.services.flatpak.updateOnActivation;

    overrides = {
      global = {
        Context = {
          filesystems = [
            "/nix/store:ro"
            "xdg-config/gtk-3.0:ro"
            "xdg-config/gtk-4.0:ro"
            "~/.themes:ro"
            "~/.icons:ro"
            "/run/current-system/sw/share/themes:ro"
            "/run/current-system/sw/share/icons:ro"
          ];
        };
        Environment = {
          TZ = cfg.identity.timeZone;
          GTK_THEME = "adw-gtk3:dark";
          GTK_APPLICATION_PREFER_DARK_THEME = "1";
        };
      };
      "org.telegram.desktop" = {
        Context = {
          filesystems = [
            "home"
          ];
        };
      };
    };
  };

  systemd.services.flatpak-update = lib.mkIf timerEnabled {
    description = "Update Flatpak applications asynchronously";
    after = ["network-online.target"];
    wants = ["network-online.target"];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.flatpak}/bin/flatpak update --noninteractive -y";
    };
  };

  systemd.timers.flatpak-update = lib.mkIf timerEnabled {
    description = "Weekly Flatpak update timer";
    wantedBy = ["timers.target"];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
  };
}
