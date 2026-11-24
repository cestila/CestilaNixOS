{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../options/lib.nix {inherit lib;};
in {
  config = lib.mkIf cfg.bundles.dev.gui.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude (
      [pkgs.pomodoro-gtk]
      ++ lib.optional (cfg.bundles.dev.aiAgents.enable && cfg.bundles.dev.aiAgents.orcaIde) pkgs.orca-ide
    );
  };
}
