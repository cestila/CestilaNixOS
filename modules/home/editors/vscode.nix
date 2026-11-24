{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../../options/lib.nix {inherit lib;};
in {
  # Install official VS Code package without declarative settings or extensions,
  # allowing native extension installation and GitHub Settings Sync.
  config = lib.mkIf cfg.editors.vscode.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude [
      pkgs.vscode
    ];
  };
}
