{
  config,
  lib,
  pkgs,
  inputs,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  shellRegistry = import ../options/shells.nix {inherit lib;};
  cestilaInstalled = cfg.desktop.hyprland.enable && shellRegistry.isShellInstalled cfg.desktop "cestila-shell";
  cestilaPrimary = cfg.desktop.hyprland.enable && cfg.desktop.shell == "cestila-shell";
in {
  config = lib.mkIf cestilaInstalled (lib.mkMerge [
    (inputs.cestila-shell.homeManagerModules.default {
      inherit config lib pkgs;
    })
    (lib.mkIf (!cestilaPrimary) {
      systemd.user.services.cestila-shell.Install.WantedBy = lib.mkForce [];
    })
  ]);
}
