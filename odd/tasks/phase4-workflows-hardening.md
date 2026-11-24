# Phase 4: `dux-shell` Popup Blur Fix, Modern Workflows, Per-Host Hardening & CI
Route: inline (cohesive security/power options, workflows, CI, and Hyprland blur fix)
Branch: main
Status: verified (just check, 8 hosts + devShell eval, Lua checks, hardening/power/Flatpak/PipeWire/legacy-vars, cnixcli hosts, and dry-run verified; live rebuild deferred to user)

## Specs
- S1: Remove the blanket `DMSBlur` (`^dms:.*$`) layer rule in `modules/home/hyprland/windowrules.nix` (which blurred full-screen transparent `:background`/`:clickcatcher` popup layers over DMS's native `ext-background-effect-v1`), add `ignore_alpha = 0` to remaining bar/swaync blur rules, and resolve Hyprland 0.57.2 deprecations (`dwindle.special_scale_factor`, `misc.layers_hog_keyboard_focus`) in `modules/home/hyprland/hyprland.nix`.
- S2: Expand `options.cestila` (`modules/options/default.nix` & `modules/options/legacy-vars.nix`) with typed `security` (`wheelNeedsPassword`, `ssh.*`, `firewall.*`, `vpn.strongswan.enable`, `allowInsecureWkhtmltopdf`, `sops.*`), `power` (`lidSwitch`, `lidSwitchExternalPower`, `lidSwitchDocked`, `idleAction`), and `services.flatpak.{updateOnActivation,autoUpdateTimer}`, plus `flake.nix` `nixConfig`, `inputs.sops-nix`, and `devShells.x86_64-linux.default`.
- S3: Harden core modules (`modules/core/{default,sops,flatpak,security,network,services,homestudio,cachix,packages}.nix`) — remove `wheelNeedsPassword` from `hosts/*/hardware.nix`, scope PipeWire `256/48000` low-latency config to `homestudio.nix`, drop stale `pam.services.swaylock`, gate `openssl-1.1.1w`/`wkhtmltopdf` behind opt-in, decouple Flatpak updates (`update.onActivation = false` + weekly `systemd.timer` + `xdg.portal.config.common.default`), preserve `cestila-note`'s intentional behavior in `hosts/*/variables.nix`, and add `.sops.yaml.example`.
- S4: Create root `Justfile`, rewrite `modules/home/scripts/cnixcli.nix` (`v2` using `nix eval` + `nvd` + `jq` with zero `awk`/`sed` flake mutation), fix external paths in `docs-parser.nix`, `qs-docs.nix`, `cheatsheets-parser.nix`, `qs-cheatsheets.nix`, and add `.github/workflows/check.yml`.
- S5: Verify `flake.lock` hygiene (only `sops-nix` added, retained revs untouched), evaluate all 8 `nixosConfigurations` + `devShell`, verify Lua syntax (`luac -p`), hardening/power/Flatpak/PipeWire assertions across hosts, `legacy-vars` compatibility, `bash -n`, `statix`/`deadnix`, and zero unexpected source compilations in dry-run.

## Tasks
- [x] T1 (S1, inline): Fix `dux-shell` popup blur in `windowrules.nix` and Hyprland 0.57.2 deprecations in `hyprland.nix`
- [x] T2 (S2, inline): Update `flake.nix` (`nixConfig`, `sops-nix`, `devShells`), `flake.lock`, `modules/options/default.nix`, and `modules/options/legacy-vars.nix`
- [x] T3 (S3, inline): Create `modules/core/sops.nix` & `.sops.yaml.example`; harden core modules, scope PipeWire low-latency to `homestudio.nix`, clean `hosts/*/hardware.nix`, and update `hosts/*/variables.nix`
- [x] T4 (S4, inline): Create `Justfile` and `.github/workflows/check.yml`, rewrite `cnixcli.nix` v2 (`scripts/default.nix`), and fix doc/cheatsheet script paths
- [x] T5 (S5, inline): Run full Phase 4 verification gate (`flake.lock` diff, 8 hosts + `devShell`, `luac -p`, hardening/power/Flatpak assertions, `legacy-vars`, `bash -n`, `statix`/`deadnix`, dry-run cache check)
- [x] T6 (S5, inline): Close ODD tracker, Engram summary, audit artifact, and user handoff report

## Log
- L1: "ya esta pasemos a la fase 4, y podemos hacer que los popup de la barra de dux-shell no me desenfoque todo"
- L2: Fixed `statix` inherit hint in `modules/core/sops.nix`, grouped repeated attrsets in `modules/options/{default,legacy-vars}.nix`, and verified `just check` (`statix` + `deadnix` + `alejandra --check` + all 8 `nixosConfigurations` + `devShells.x86_64-linux.default`), `luac -p` on `rules.lua`/`looknfeel.lua` (`DMSBlur` removed, `ignore_alpha = 0` added, `special_scale_factor` removed, `layers.layers_hog_keyboard_focus = true`), hardening/power/Flatpak/PipeWire/`legacy-vars` assertions, `bash -n` on `cnixcli`/`zcli`/doc scripts, live `cnixcli hosts`, and `cestila-note` dry-run (44 trivial derivations, 0 source builds).
