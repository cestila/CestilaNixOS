{
  config,
  lib,
  ...
}: {
  config = lib.mkIf config.cestila.desktop.cosmic.enable {
    services.desktopManager.cosmic.enable = true;
    services.displayManager.cosmic-greeter.enable = false; # Keep current DM (LY or SDDM)
  };
}
