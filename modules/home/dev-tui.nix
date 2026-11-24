{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../options/lib.nix {inherit lib;};
in {
  config = lib.mkIf cfg.bundles.dev.tui.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude (
      (with pkgs; [
        pomodoro-gtk
        glow
        mdcat
        mermaid-cli
      ])
      ++ lib.optional (cfg.bundles.dev.aiAgents.enable && cfg.bundles.dev.aiAgents.antigravityCli) pkgs.google-antigravity-cli
    );

    # Default editor in terminal dev mode
    home.sessionVariables = {
      EDITOR = lib.mkDefault "nvim";
      VISUAL = lib.mkDefault "nvim";
    };
  };
}
