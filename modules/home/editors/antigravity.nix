{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../../options/lib.nix {inherit lib;};
in {
  # Google Antigravity IDE & CLI (no declarative home config overwrites)
  config = lib.mkIf cfg.editors.antigravity.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude (
      [pkgs.google-antigravity]
      ++ lib.optional (cfg.bundles.dev.aiAgents.enable && cfg.bundles.dev.aiAgents.antigravityCli) pkgs.google-antigravity-cli
    );
  };
}
