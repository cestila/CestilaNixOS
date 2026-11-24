{
  pkgs,
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../../options/lib.nix {inherit lib;};
in {
  config = lib.mkIf cfg.editors.zed.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude [
      pkgs.zed-editor
      pkgs.nodejs
    ];
    # Seed Zed config only when missing so user customizations and extensions persist across rebuilds
    home.activation.copyZed = lib.hm.dag.entryAfter ["writeBoundary"] ''
      if [ ! -d "$HOME/.config/zed" ]; then
        $DRY_RUN_CMD mkdir -p "$HOME/.config/zed"
        $DRY_RUN_CMD cp -r ${toString ./zed}/* "$HOME/.config/zed/"
        $DRY_RUN_CMD chmod -R u+w "$HOME/.config/zed"
      fi
    '';
  };
}
