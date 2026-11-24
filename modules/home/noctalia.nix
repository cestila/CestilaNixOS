{
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  shellRegistry = import ../options/shells.nix {inherit lib;};
in {
  # Noctalia v5 is provided at the NixOS level via programs.noctalia (cached pkgs.noctalia binary).
  config = lib.mkIf (cfg.desktop.hyprland.enable && shellRegistry.isShellInstalled cfg.desktop "noctalia") {
    # Ensure writable config directories exist for runtime themes and plugins.
    home.activation.ensureNoctaliaConfigDirs = lib.hm.dag.entryAfter ["writeBoundary"] ''
      set -eu
      $DRY_RUN_CMD mkdir -p "$HOME/.config/noctalia/colorschemes" "$HOME/.config/noctalia/plugins"
    '';
  };
}
