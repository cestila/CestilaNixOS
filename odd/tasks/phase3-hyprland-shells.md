# Phase 3: Unified Hyprland Lua (v0.57+) & Desktop Shell Capabilities Registry
Route: inline (cohesive shell registry, Hyprland Lua generators, and cross-module alignment)
Branch: main
Status: verified (all 8 hosts, Lua bytecode syntax, dry-run cache checks, legacy-vars, and extraShells verified; live rebuild deferred to user)

## Specs
- S1: Introduce a single declarative Shell Capabilities Registry (`modules/options/shells.nix`) covering all 6 shells (`dux-shell`, `serpantinum`, `cestila-shell`, `noctalia`, `ryoku`, `waybar`) with `needsQuickshell`, `ownsNotifications`, `ownsTray`, `ownsWallpaper`, `ownsClipboard`, `systemdUnit`, `launchCmd`, and `killPattern`, plus `cestila.desktop.extraShells` and pure helpers.
- S2: Migrate `noctalia` from stale `inputs.noctalia` to nixpkgs `programs.noctalia` (`pkgs.noctalia` 5.5.0 cached binary), remove `inputs.noctalia` from `flake.nix`, prune `flake.lock` with zero rev changes to retained inputs, and update `modules/home/noctalia.nix` and `modules/home/scripts/restart.noctalia`.
- S3: Unify per-shell NixOS and Home Manager units (`dms`, `noctalia`, `serpantinum`, `cestila-shell`, `ryoku-bar`, `waybar`) supporting `extraShells` without autostart conflicts, clean `modules/core/quickshell.nix` (drop Qt5/duplicate `qt5compat`), gate `modules/core/packages.nix` tools (`cliphist`, `waypaper`, `awww`, `nwg-*`), and align `swaync.nix`, `hide-tray-applets.nix`, and `overview.nix`.
- S4: Make `hypr/lua/monitors.lua` dynamically generated from `cestila.desktop.hyprland.monitors` (with `extraMonitorSettings` fallback parser) and replace legacy hyprlang animation includes with `modules/home/hyprland/animations.nix` driven by typed `cestila.desktop.hyprland.animation` enum (preserving `animChoice` compat).
- S5: Refactor `modules/home/hyprland/exec-once.nix` via the shell registry (remove cross-shell killall spaghetti, fix broken `ryoku`/`cestila-shell` launch commands, ensure `awww-daemon` on `waybar`, drop contradictory `nm-applet`).
- S6: Refactor `modules/home/hyprland/binds.nix` to eliminate collisions (`SUPER+K` -> `SUPER+slash` & `SUPER+CTRL+K`, `cestila-shell` sidebar `SUPER+B`/`SUPER+C`), wire `SUPER+Tab` for `overview`, guard optional app binds, provide co-located per-shell keybinds for all 6 shells, support `extraBindsLua`, and fix `modules/home/scripts/keybinds.nix` (`list-keybinds`) for `binds.lua`.
- S7: Ship live shell switcher `cshell` (`modules/home/scripts/cshell.nix`) supporting `list`, `status`, `restart`, and `switch <shell>`, and update all 4 `hosts/*/variables.nix` to typed `monitors` and `animation`.
- S8: Preserve 100% backward compatibility with `legacy-vars.nix` and `cestila-note` functionality, evaluate all 8 `nixosConfigurations` cleanly, validate Lua syntax, verify `extraShells` and zero unexpected source builds in dry-run.

## Tasks
- [x] T1 (S1, S8, inline): Create `modules/options/shells.nix`, add `animationFromPath` and `parseMonitorLines` to `modules/options/lib.nix`, and expand `modules/options/default.nix`
- [x] T2 (S2, inline): Migrate `noctalia` to cached nixpkgs `programs.noctalia`, prune `inputs.noctalia` from `flake.nix` & `flake.lock`, update `modules/home/noctalia.nix` and `restart.noctalia`
- [x] T3 (S3, inline): Align core & home shell modules, systemd units (`WantedBy` for `extraShells`), `quickshell.nix`, `packages.nix`, `swaync.nix`, `hide-tray-applets.nix`, and `overview.nix`
- [x] T4 (S4, inline): Generate dynamic `monitors.lua` in `hyprland.nix`, create declarative Lua `modules/home/hyprland/animations.nix`, and update `modules/home/hyprland/default.nix`
- [x] T5 (S5, S6, S8, inline): Refactor `exec-once.nix`, `binds.nix`, and `scripts/keybinds.nix` (`list-keybinds`)
- [x] T6 (S7, inline): Create `modules/home/scripts/cshell.nix`, wire in `scripts/default.nix`, and update all 4 `hosts/*/variables.nix`
- [x] T7 (S8, inline): Run full Phase 3 verification gate (`flake.lock` diff, all 8 hosts eval, Lua syntax/output inspection, `legacy-vars`, `extraShells`, dry-run binary cache checks)
- [x] T8 (S8, inline): Finalize ODD tracker, Engram summary, audit artifact update, and user handoff report

## Log
- L1: "ya esta el rebuild pasemos a la fase 3"
- L2: Fixed `systemd.user.services` mkIf scoping (eliminating empty `unit-noctalia.service.drv`/`serpantinum.service.drv` stubs) and added `builtins.unsafeDiscardStringContext` in `animationFromPath`. Verified all 8 `nixosConfigurations`, `cestila-note` dry-run (29 config/script/unit derivations, 0 source builds, 0 stub units), `oem` cached `noctalia-5.5.0`, `luac -p` across `cestila-note`/`intel`/`oem` and all 11 animation presets, `legacy-vars` (`barChoice="dux"`, `extraMonitorSettings`, `animChoice`), `extraShells`, `bash -n` on `restart.noctalia`/`cshell`, and `list-keybinds` awk output. Legacy `modules/home/hyprland/animations-*.nix` (12 files) left unreferenced for manual removal.
