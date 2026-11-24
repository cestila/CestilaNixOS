{
  config,
  lib,
  osConfig,
  pkgs,
  host,
  ...
}: let
  cfg = osConfig.cestila;
  shellRegistry = import ../../options/shells.nix {inherit lib;};
in {
  config = lib.mkIf (cfg.desktop.hyprland.enable && shellRegistry.isShellInstalled cfg.desktop "waybar") (
    import cfg.desktop.waybar.preset {
      inherit config lib pkgs host;
      vars = {
        clock24h = cfg.desktop.waybar.clock24h;
      };
    }
  );
}
