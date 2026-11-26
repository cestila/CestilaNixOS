{lib}: rec {
  shellNames = [
    "dux-shell"
    "serpantinum"
    "cestila-shell"
    "noctalia"
    "ryoku"
    "waybar"
  ];

  # Declarative capability matrix per desktop shell.
  # Keeps Core (Quickshell/systemd/packages) and Home (autostart/binds/tray/notifications) synchronized.
  shells = {
    "dux-shell" = {
      needsQuickshell = true;
      ownsNotifications = true;
      ownsTray = true;
      ownsWallpaper = false;
      ownsClipboard = true;
      ownsPolkit = true;
      systemdUnit = "dms.service";
      launchCmd = "dms run";
      killPattern = "dms";
    };
    "serpantinum" = {
      needsQuickshell = true;
      ownsNotifications = true;
      ownsTray = true;
      ownsWallpaper = true;
      ownsClipboard = false;
      ownsPolkit = false;
      systemdUnit = "serpantinum.service";
      launchCmd = "serpantinumd start";
      killPattern = "serpantinumd";
    };
    "cestila-shell" = {
      needsQuickshell = true;
      ownsNotifications = false;
      ownsTray = true;
      ownsWallpaper = false;
      ownsClipboard = false;
      ownsPolkit = false;
      systemdUnit = "cestila-shell.service";
      launchCmd = "quickshell -p ~/.config/quickshell/cestila-shell/shell.qml";
      killPattern = "quickshell.*cestila-shell";
    };
    "noctalia" = {
      needsQuickshell = false;
      ownsNotifications = true;
      ownsTray = true;
      ownsWallpaper = true;
      ownsClipboard = true;
      ownsPolkit = false;
      systemdUnit = "noctalia.service";
      launchCmd = "noctalia";
      killPattern = "noctalia";
    };
    "ryoku" = {
      needsQuickshell = true;
      ownsNotifications = false;
      ownsTray = true;
      ownsWallpaper = false;
      ownsClipboard = false;
      ownsPolkit = false;
      systemdUnit = "ryoku-bar.service";
      launchCmd = "quickshell -p ~/.config/quickshell/ryoku-bar/shell.qml";
      killPattern = "quickshell.*ryoku-bar";
    };
    "waybar" = {
      needsQuickshell = false;
      ownsNotifications = false;
      ownsTray = false;
      ownsWallpaper = false;
      ownsClipboard = false;
      ownsPolkit = false;
      systemdUnit = null;
      launchCmd = "waybar";
      killPattern = "waybar";
    };
  };

  getShell = name: shells.${name};

  installedShells = desktopCfg: lib.unique ([desktopCfg.shell] ++ desktopCfg.extraShells);

  isShellInstalled = desktopCfg: name: builtins.elem name (installedShells desktopCfg);

  anyShellMatches = desktopCfg: pred: builtins.any (name: pred shells.${name}) (installedShells desktopCfg);
}
