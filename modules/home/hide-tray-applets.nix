# Hide the NetworkManager and Blueman tray applets from XDG autostart
# when the active shell provides its own network/bluetooth indicators.
{
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  shellRegistry = import ../options/shells.nix {inherit lib;};
  hideApplets = cfg.desktop.hyprland.enable && (shellRegistry.getShell cfg.desktop.shell).ownsTray;
in {
  config = lib.mkIf hideApplets {
    xdg.configFile."autostart/nm-applet.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Network Manager Applet
      Hidden=true
    '';
    xdg.configFile."autostart/blueman.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Blueman Applet
      Hidden=true
    '';
  };
}
