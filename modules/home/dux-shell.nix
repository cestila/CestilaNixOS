{
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  shellRegistry = import ../options/shells.nix {inherit lib;};
in {
  # Dux Shell is provided at the NixOS level via programs.dux-shell using the cached pkgs.dux-shell binary from nixpkgs.
  config = lib.mkIf (cfg.desktop.hyprland.enable && shellRegistry.isShellInstalled cfg.desktop "dux-shell") {
    # Disable Stylix's auto-generated read-only store symlinks for settings.json and session.json
    # so Dux Shell can persist wallpapers, themes, and GUI settings changes without permission errors.
    stylix.targets.dank-material-shell.enable = false;

    # Ensure settings.json and session.json remain mutable files for GUI persistence
    home.activation.setupDuxPersistence = lib.hm.dag.entryAfter ["writeBoundary"] ''
      SETTINGS_FILE="$HOME/.config/dms/settings.json"
      mkdir -p "$HOME/.config/dms"
      if [ -L "$SETTINGS_FILE" ]; then
        SRC=$(readlink -f "$SETTINGS_FILE")
        rm -f "$SETTINGS_FILE"
        if [ -f "$SRC" ]; then
          cp "$SRC" "$SETTINGS_FILE"
        else
          echo "{}" > "$SETTINGS_FILE"
        fi
        chmod 644 "$SETTINGS_FILE"
      fi

      SESSION_FILE="$HOME/.local/state/dms/session.json"
      mkdir -p "$HOME/.local/state/dms"
      if [ -L "$SESSION_FILE" ]; then
        SRC=$(readlink -f "$SESSION_FILE")
        rm -f "$SESSION_FILE"
        if [ -f "$SRC" ]; then
          cp "$SRC" "$SESSION_FILE"
        else
          echo "{}" > "$SESSION_FILE"
        fi
        chmod 644 "$SESSION_FILE"
      fi
    '';
  };
}
