{
  pkgs,
  lib,
  osConfig,
}: let
  shellRegistry = import ../../options/shells.nix {inherit lib;};
  desktopCfg = osConfig.cestila.desktop;
  primaryShell = desktopCfg.shell;
  installed = shellRegistry.installedShells desktopCfg;
  mkCaseBlock = fn:
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (name: caps: ''      "${name}") echo "${fn name caps}" ;;'') shellRegistry.shells
    );
in
  pkgs.writeShellScriptBin "cshell" ''
    #!/usr/bin/env bash
    set -euo pipefail

    PRIMARY_SHELL="${primaryShell}"
    ALL_SHELLS=( ${lib.concatStringsSep " " (map (s: ''"${s}"'') shellRegistry.shellNames)} )
    INSTALLED_SHELLS=( ${lib.concatStringsSep " " (map (s: ''"${s}"'') installed)} )

    shell_unit() {
      case "$1" in
    ${mkCaseBlock (_: caps:
      if caps.systemdUnit != null
      then caps.systemdUnit
      else "")}
      *) echo "" ;;
      esac
    }

    shell_owns_notifications() {
      case "$1" in
    ${mkCaseBlock (_: caps:
      if caps.ownsNotifications
      then "1"
      else "0")}
      *) echo "0" ;;
      esac
    }

    shell_owns_tray() {
      case "$1" in
    ${mkCaseBlock (_: caps:
      if caps.ownsTray
      then "1"
      else "0")}
      *) echo "0" ;;
      esac
    }

    shell_needs_qs() {
      case "$1" in
    ${mkCaseBlock (_: caps:
      if caps.needsQuickshell
      then "1"
      else "0")}
      *) echo "0" ;;
      esac
    }

    is_known_shell() {
      local s
      for s in "''${ALL_SHELLS[@]}"; do
        [[ "$s" == "$1" ]] && return 0
      done
      return 1
    }

    is_installed_shell() {
      local s
      for s in "''${INSTALLED_SHELLS[@]}"; do
        [[ "$s" == "$1" ]] && return 0
      done
      return 1
    }

    is_shell_active() {
      local unit
      unit="$(shell_unit "$1")"
      if [[ -n "$unit" ]]; then
        systemctl --user is-active --quiet "$unit" 2>/dev/null
      else
        ${pkgs.procps}/bin/pgrep -x "$1" >/dev/null 2>&1
      fi
    }

    detect_active_shell() {
      local s
      for s in "''${INSTALLED_SHELLS[@]}"; do
        if is_shell_active "$s"; then
          echo "$s"
          return 0
        fi
      done
      echo ""
    }

    stop_shell() {
      local target="$1"
      local unit
      unit="$(shell_unit "$target")"
      if [[ -n "$unit" ]]; then
        systemctl --user stop "$unit" >/dev/null 2>&1 || true
      else
        ${pkgs.procps}/bin/pkill -TERM -x "$target" >/dev/null 2>&1 || true
      fi
    }

    reconcile_swaync() {
      local target="$1"
      if [[ "$(shell_owns_notifications "$target")" == "1" ]]; then
        systemctl --user stop swaync.service >/dev/null 2>&1 || true
      elif systemctl --user list-unit-files swaync.service >/dev/null 2>&1; then
        systemctl --user start swaync.service >/dev/null 2>&1 || true
      fi
    }

    start_shell() {
      local target="$1"
      local unit
      unit="$(shell_unit "$target")"
      if [[ -n "$unit" ]]; then
        systemctl --user restart "$unit"
      else
        nohup setsid waybar >/dev/null 2>&1 &
      fi
    }

    cmd_list() {
      local s badge notif tray qs
      printf "Primary shell: %s\n\n" "$PRIMARY_SHELL"
      for s in "''${ALL_SHELLS[@]}"; do
        if [[ "$s" == "$PRIMARY_SHELL" ]]; then
          badge="[primary]"
        elif is_installed_shell "$s"; then
          badge="[installed]"
        else
          badge="[not installed]"
        fi
        qs="$( [[ "$(shell_needs_qs "$s")" == "1" ]] && echo "yes" || echo "no" )"
        notif="$( [[ "$(shell_owns_notifications "$s")" == "1" ]] && echo "yes" || echo "no" )"
        tray="$( [[ "$(shell_owns_tray "$s")" == "1" ]] && echo "yes" || echo "no" )"
        printf "  %-14s %-16s (quickshell=%-3s notifications=%-3s tray=%-3s)\n" "$s" "$badge" "$qs" "$notif" "$tray"
      done
    }

    cmd_status() {
      local active s state unit swaync_state
      active="$(detect_active_shell)"
      printf "Configured primary: %s\n" "$PRIMARY_SHELL"
      printf "Currently active:   %s\n\n" "''${active:-none}"
      for s in "''${INSTALLED_SHELLS[@]}"; do
        unit="$(shell_unit "$s")"
        if is_shell_active "$s"; then
          state="active"
        else
          state="inactive"
        fi
        printf "  %-14s %-10s (unit=%s)\n" "$s" "$state" "''${unit:-process}"
      done
      if systemctl --user is-active --quiet swaync.service 2>/dev/null; then
        swaync_state="active"
      else
        swaync_state="inactive"
      fi
      printf "  %-14s %s\n" "swaync" "$swaync_state"
    }

    cmd_switch() {
      local target="''${1:-}"
      if [[ -z "$target" ]]; then
        echo "Error: missing shell name. Run 'cshell list' to see options." >&2
        exit 1
      fi
      if ! is_known_shell "$target"; then
        echo "Error: unknown shell '$target'. Valid shells: ''${ALL_SHELLS[*]}" >&2
        exit 1
      fi
      if ! is_installed_shell "$target"; then
        echo "Error: shell '$target' is not pre-installed on this host." >&2
        echo "Add it to your host config:" >&2
        echo "  cestila.desktop.extraShells = [ \"$target\" ];" >&2
        exit 1
      fi

      local s
      for s in "''${INSTALLED_SHELLS[@]}"; do
        if [[ "$s" != "$target" ]]; then
          stop_shell "$s"
        fi
      done

      reconcile_swaync "$target"
      start_shell "$target"
      echo "Switched live shell to '$target' (ephemeral for this session; set cestila.desktop.shell = \"$target\"; to persist across rebuilds)."
    }

    cmd_restart() {
      local target="''${1:-}"
      if [[ -z "$target" ]]; then
        target="$(detect_active_shell)"
        target="''${target:-$PRIMARY_SHELL}"
      fi
      if ! is_known_shell "$target" || ! is_installed_shell "$target"; then
        echo "Error: shell '$target' is not installed on this host." >&2
        exit 1
      fi
      start_shell "$target"
      echo "Restarted shell '$target'."
    }

    usage() {
      cat <<'EOF'
Usage: cshell <command> [args]

Commands:
  list             Show all supported shells and capabilities
  status           Show active shell and systemd unit states
  restart [shell]  Restart the active (or specified) installed shell
  switch <shell>   Live-switch between installed primary/extraShells
  help             Show this help message
EOF
    }

    case "''${1:-help}" in
      list) cmd_list ;;
      status) cmd_status ;;
      switch) cmd_switch "''${2:-}" ;;
      restart) cmd_restart "''${2:-}" ;;
      help|-h|--help) usage ;;
      *)
        echo "Unknown command: $1" >&2
        usage >&2
        exit 1
        ;;
    esac
  ''
