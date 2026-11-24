{
  pkgs,
  lib,
  osConfig,
  host ? "default",
  profile ? "intel",
  backupFiles ? [],
}: let
  configuredFlake = osConfig.cestila.identity.flakePath;
  defaultFlakeExpr =
    if configuredFlake != null
    then configuredFlake
    else "";

  cnixcliBin = pkgs.writeShellScriptBin "cnixcli" ''
    #!/usr/bin/env bash
    set -euo pipefail

    readonly DEFAULT_HOST="${host}"
    readonly DEFAULT_PROFILE="${profile}"
    readonly CONFIGURED_FLAKE="${defaultFlakeExpr}"
    readonly BACKUP_FILES=( ${lib.concatMapStringsSep " " (f: ''"${f}"'') backupFiles} )

    if [[ -t 1 ]]; then
      RED=$'\033[0;31m'; GREEN=$'\033[0;32m'; YELLOW=$'\033[1;33m'; BLUE=$'\033[0;34m'; BOLD=$'\033[1m'; NC=$'\033[0m'
    else
      RED=""; GREEN=""; YELLOW=""; BLUE=""; BOLD=""; NC=""
    fi

    log_info()  { printf '%s[INFO]%s %s\n' "$BLUE" "$NC" "$*"; }
    log_ok()    { printf '%s[OK]%s %s\n' "$GREEN" "$NC" "$*"; }
    log_warn()  { printf '%s[WARN]%s %s\n' "$YELLOW" "$NC" "$*"; }
    log_err()   { printf '%s[ERR]%s %s\n' "$RED" "$NC" "$*" >&2; }

    resolve_flake_dir() {
      local candidate
      for candidate in "''${NH_FLAKE:-}" "$CONFIGURED_FLAKE" "$HOME/workspace/Personales/CestilaNixOS" "$HOME/CestilaNixOS" "$HOME/my-cestilanixos"; do
        if [[ -n "$candidate" && -f "$candidate/flake.nix" ]]; then
          printf '%s\n' "$candidate"
          return 0
        fi
      done
      log_err "Could not locate CestilaNixOS flake (set NH_FLAKE or cestila.identity.flakePath)."
      exit 1
    }

    PROJECT_DIR="$(resolve_flake_dir)"
    FLAKE_URI="git+file://$PROJECT_DIR"
    CURRENT_HOST="$(hostname -s 2>/dev/null || echo "$DEFAULT_HOST")"

    resolve_host() {
      local requested="''${1:-}"
      if [[ -n "$requested" ]]; then
        printf '%s\n' "$requested"
      else
        printf '%s\n' "$CURRENT_HOST"
      fi
    }

    list_flake_hosts() {
      nix eval --json "$FLAKE_URI#nixosConfigurations" --apply builtins.attrNames | ${pkgs.jq}/bin/jq -r '.[]'
    }

    verify_host_exists() {
      local target="$1"
      if ! list_flake_hosts | ${pkgs.gnugrep}/bin/grep -Fxq "$target"; then
        log_err "Host '$target' is not declared in $PROJECT_DIR/flake.nix."
        log_info "Available configurations:"
        list_flake_hosts | sed 's/^/  - /' >&2
        exit 1
      fi
    }

    cleanup_backups() {
      local f target
      for f in "''${BACKUP_FILES[@]}"; do
        target="$HOME/$f"
        if [[ -e "$target" ]]; then
          rm -f "$target"
          log_info "Removed stale backup file: $target"
        fi
      done
    }

    cmd_hosts() {
      log_info "Declared NixOS configurations in $PROJECT_DIR:"
      nix eval --json "$FLAKE_URI#nixosConfigurations" \
        --apply 'cfgs: builtins.mapAttrs (_: c: { shell = c.config.cestila.desktop.shell; displayManager = c.config.cestila.desktop.displayManager; }) cfgs' \
        | ${pkgs.jq}/bin/jq -r 'to_entries[] | "  \(.key | . + (" " * (20 - length))) shell=\(.value.shell) dm=\(.value.displayManager)"'
    }

    cmd_info() {
      printf '%sCestilaNixOS Status%s\n' "$BOLD" "$NC"
      printf '  Host:           %s (fallback=%s, profile=%s)\n' "$CURRENT_HOST" "$DEFAULT_HOST" "$DEFAULT_PROFILE"
      printf '  Flake path:     %s\n' "$PROJECT_DIR"
      if command -v cshell >/dev/null 2>&1; then
        printf '\n'
        cshell status || true
      fi
      printf '\n'
      cmd_hosts
    }

    cmd_eval() {
      local target="''${1:-all}"
      if [[ "$target" == "all" ]]; then
        local h drv
        while IFS= read -r h; do
          drv=$(nix eval --raw "$FLAKE_URI#nixosConfigurations.$h.config.system.build.toplevel.drvPath")
          log_ok "$h -> $drv"
        done < <(list_flake_hosts)
      else
        verify_host_exists "$target"
        local drv
        drv=$(nix eval --raw "$FLAKE_URI#nixosConfigurations.$target.config.system.build.toplevel.drvPath")
        log_ok "$target -> $drv"
      fi
    }

    cmd_dry_run() {
      local target
      target="$(resolve_host "''${1:-}")"
      verify_host_exists "$target"
      log_info "Running dry-run for '$target'..."
      nix build --dry-run "$FLAKE_URI#nixosConfigurations.$target.config.system.build.toplevel"
    }

    cmd_diff() {
      local target tmpdir
      target="$(resolve_host "''${1:-}")"
      verify_host_exists "$target"
      tmpdir="$(mktemp -d)"
      trap 'rm -rf "$tmpdir"' EXIT
      log_info "Building '$target' without activating..."
      nix build -o "$tmpdir/result" "$FLAKE_URI#nixosConfigurations.$target.config.system.build.toplevel"
      ${pkgs.nvd}/bin/nvd diff /run/current-system "$tmpdir/result"
    }

    run_nh_os() {
      local action="$1"
      shift
      local target=""
      local -a nh_args=()
      while [[ $# -gt 0 ]]; do
        case "$1" in
          --)
            shift
            nh_args+=("--" "$@")
            break
            ;;
          -*)
            nh_args+=("$1")
            shift
            ;;
          *)
            if [[ -z "$target" ]]; then
              target="$1"
            else
              nh_args+=("$1")
            fi
            shift
            ;;
        esac
      done
      target="$(resolve_host "$target")"
      verify_host_exists "$target"
      cleanup_backups
      log_info "Running: nh os $action $PROJECT_DIR -H $target ''${nh_args[*]}"
      nh os "$action" "$PROJECT_DIR" -H "$target" "''${nh_args[@]}"
    }

    cmd_update() {
      local first="''${1:-}"
      if [[ -n "$first" && "$first" != -* ]]; then
        log_info "Updating single flake input '$first'..."
        nix flake update "$first" --flake "$PROJECT_DIR"
        cmd_dry_run "$CURRENT_HOST"
      else
        local target
        target="$(resolve_host "")"
        verify_host_exists "$target"
        cleanup_backups
        nh os switch --update "$PROJECT_DIR" -H "$target" "$@"
      fi
    }

    cmd_list_gens() {
      nixos-rebuild list-generations
    }

    cmd_trim() {
      local keep="''${1:-5}"
      nh clean all --keep "$keep"
    }

    cmd_clean() {
      nh clean all --keep-since 7d --keep 5
      nix-store --optimise
    }

    cmd_doom() {
      local action="''${1:-status}"
      local target="$CURRENT_HOST"
      local enabled
      enabled=$(nix eval --json "$FLAKE_URI#nixosConfigurations.$target.config.cestila.editors.doomEmacs.enable" 2>/dev/null || echo "false")

      case "$action" in
        status)
          printf 'Doom Emacs Nix option (cestila.editors.doomEmacs.enable on %s): %s\n' "$target" "$enabled"
          if [[ -x "$HOME/.config/emacs/bin/doom" ]]; then
            "$HOME/.config/emacs/bin/doom" version || true
          else
            log_info "Doom repository not cloned yet at ~/.config/emacs"
          fi
          ;;
        install)
          if [[ "$enabled" != "true" ]]; then
            log_err "Enable Doom Emacs declaratively first in your host config:"
            echo "  cestila.editors.doomEmacs.enable = true;"
            exit 1
          fi
          if command -v get-doom >/dev/null 2>&1; then
            get-doom
          else
            log_err "get-doom script not found in PATH (run switch/rebuild first)."
            exit 1
          fi
          ;;
        update)
          if [[ -x "$HOME/.config/emacs/bin/doom" ]]; then
            "$HOME/.config/emacs/bin/doom" upgrade
          else
            log_err "Doom Emacs not installed at ~/.config/emacs"
            exit 1
          fi
          ;;
        remove)
          log_info "Remove ~/.config/emacs manually and set cestila.editors.doomEmacs.enable = false; in your host config."
          ;;
        *)
          log_err "Unknown doom action '$action'. Use: status | install | update | remove"
          exit 1
          ;;
      esac
    }

    print_help() {
      cat <<'EOF'
cnixcli v2 - CestilaNixOS Workflow CLI

Usage: cnixcli <command> [args]

System Lifecycle:
  switch | rebuild [host] [-- <nh args>]   Build & activate NixOS configuration
  test [host] [-- <nh args>]               Activate temporarily without boot entry
  boot | rebuild-boot [host] [-- <nh args>] Build & set as next boot default
  diff [host]                              Build without activating and run nvd diff
  dry-run [host]                           Preview binary cache fetches vs builds
  eval | check [host|all]                  Evaluate host (or all hosts) via nix eval
  update [input] [-- <nh args>]            Update one flake input + dry-run, or nh switch --update
  list-gens                                List system generations
  trim [keep]                              Keep last N generations (default: 5)
  clean | cleanup                          Clean generations (>7d, keep 5) & optimise store

Inspection & Tools:
  info | diag                              Show host, flake path, shell status & hosts
  hosts                                    List declared NixOS configs & desktop shells
  shell [list|status|switch|restart ...]   Delegate to cshell live shell switcher
  doom [status|install|update|remove]      Manage Doom Emacs state
  help | -h | --help                       Show this help message
EOF
    }

    case "''${1:-help}" in
      info|diag)         cmd_info ;;
      hosts)             cmd_hosts ;;
      eval|check)        shift; cmd_eval "''${1:-all}" ;;
      dry-run)           shift; cmd_dry_run "''${1:-}" ;;
      diff)              shift; cmd_diff "''${1:-}" ;;
      test)              shift; run_nh_os test "$@" ;;
      switch|rebuild)    shift; run_nh_os switch "$@" ;;
      boot|rebuild-boot) shift; run_nh_os boot "$@" ;;
      update)            shift; cmd_update "$@" ;;
      shell)             shift; exec cshell "$@" ;;
      list-gens)         cmd_list_gens ;;
      trim)              shift; cmd_trim "''${1:-5}" ;;
      clean|cleanup)     cmd_clean ;;
      doom)              shift; cmd_doom "''${1:-status}" ;;
      help|-h|--help)    print_help ;;
      *)
        log_err "Unknown command: $1"
        print_help >&2
        exit 1
        ;;
    esac
  '';

  zcliCompat = pkgs.writeShellScriptBin "zcli" ''
    echo "WARNING: 'zcli' is deprecated. Use 'cnixcli' instead." >&2
    exec ${cnixcliBin}/bin/cnixcli "$@"
  '';
in
  pkgs.symlinkJoin {
    name = "cnixcli";
    paths = [cnixcliBin zcliCompat];
  }
