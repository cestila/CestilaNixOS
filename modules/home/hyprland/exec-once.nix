{
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  shellRegistry = import ../../options/shells.nix {inherit lib;};
  primaryShell = cfg.desktop.shell;
  primaryCaps = shellRegistry.getShell primaryShell;
  stylixImage = cfg.desktop.stylixImage;

  coreExec = [
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE"
    "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE"
    "systemctl --user start hyprland-session.target"
  ];

  # A shell that registers its own polkit authentication agent must not have
  # hyprpolkitagent started as well: the second registration fails with
  # "An authentication agent already exists for the given subject".
  polkitExec = lib.optionals (!primaryCaps.ownsPolkit) [
    "systemctl --user start hyprpolkitagent"
  ];

  clipboardExec = lib.optionals (!primaryCaps.ownsClipboard) [
    "wl-paste --type text --watch cliphist store"
    "wl-paste --type image --watch cliphist store"
  ];

  notificationsExec = lib.optionals (!primaryCaps.ownsNotifications) [
    "systemctl --user restart swaync.service"
  ];

  trayExec = lib.optionals (!primaryCaps.ownsTray) [
    "nm-applet --indicator"
  ];

  wallpaperExec = lib.optionals cfg.desktop.hyprland.wallpaperDaemon.enable [
    "sh -c 'pgrep -x awww-daemon >/dev/null || awww-daemon'"
    "sh -c 'sleep 1.5 && (qs-wallpapers-restore || waypaper --wallpaper ${stylixImage} --backend awww)'"
  ];

  overviewExec = lib.optionals cfg.desktop.hyprland.overview.enable [
    "qs -c overview"
  ];

  shellExec =
    if primaryCaps.systemdUnit != null
    then ["systemctl --user restart ${primaryCaps.systemdUnit}"]
    else ["sh -c 'pkill -x ${primaryCaps.killPattern} || true; ${primaryCaps.launchCmd}'"];

  allExec =
    coreExec
    ++ polkitExec
    ++ clipboardExec
    ++ notificationsExec
    ++ trayExec
    ++ wallpaperExec
    ++ overviewExec
    ++ shellExec;

  formatExec = cmd: "    hl.exec_cmd([[" + cmd + "]])\n";
in {
  config = lib.mkIf cfg.desktop.hyprland.enable {
    xdg.configFile."hypr/lua/autostart.lua".text = ''
      -- Autostart processes (${primaryShell})
      hl.on("hyprland.start", function ()
      ${lib.concatMapStrings formatExec allExec}
      end)
    '';
  };
}
