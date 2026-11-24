{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.cestila;
  shellRegistry = import ../options/shells.nix {inherit lib;};
  needsQuickshell =
    cfg.desktop.hyprland.enable
    && (shellRegistry.anyShellMatches cfg.desktop (s: s.needsQuickshell) || cfg.desktop.hyprland.overview.enable);
in {
  config = lib.mkIf needsQuickshell {
    environment.systemPackages = with pkgs; [
      quickshell

      # Qt6 QML dependencies (qt5compat is required by Quickshell Overview)
      qt6.qt5compat
      qt6.qtbase
      qt6.qtquick3d
      qt6.qtwayland
      qt6.qtdeclarative
      qt6.qtsvg
    ];

    environment.variables = {
      QML_IMPORT_PATH = "${pkgs.qt6.qt5compat}/lib/qt-6/qml:${pkgs.qt6.qtbase}/lib/qt-6/qml";
    };

    # make sure Qt applications work properly
    environment.sessionVariables = {
      QT_QPA_PLATFORM = "wayland;xcb";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    };
  };
}
