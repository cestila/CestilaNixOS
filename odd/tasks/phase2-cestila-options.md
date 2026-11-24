# Phase 2: Typed `cestila.*` Options Schema, Composable App Groups & `pkgs/` Extraction
Route: inline (single cohesive schema migration across NixOS, Home Manager, and host configs)
Status: verified (evaluation and dry-run complete; live activation deferred to user)

## Specs
- S1: Define a single typed NixOS options schema (`options.cestila`) in `modules/options/default.nix` with enums, defaults, and auto-coherence (`desktop.terminal` -> `terminals.*`, `bundles.dev.tui` -> `terminals.herdr`, `bundles.dev.gui` -> `editors.{vscode,zed,antigravity}`).
- S2: Support composable app bundles with subgroups (`devops.{kubernetes,iac,databases,networkTools,clouds,freelens}`, `dev.{python,aiAgents}`) and per-host `packages.{exclude,extraSystem,extraHome}` using `filterPackages` (`modules/options/lib.nix`).
- S3: Extract custom package derivations (`anydoc`, `huaweicloud-cli`, `openpencil`, `orca-ide`) from `modules/core/` into `pkgs/` and point `modules/core/overlays.nix` to `../../pkgs/...`.
- S4: Migrate all `modules/core/*`, `profiles/*`, `modules/home/*`, and all 4 `hosts/*` configurations from raw `specialArgs.vars` to `config.cestila` / `osConfig.cestila` using unconditional imports + `lib.mkIf` (zero infinite recursion) and 100% package/service parity on `cestila-note`.
- S5: Preserve backward compatibility for external wrapper flakes passing legacy `vars` to `lib.mkNixosSystem` via `modules/options/legacy-vars.nix`.
- S6: Verify all 8 `nixosConfigurations` evaluate cleanly, auto-coherence & `filterPackages` & `legacy-vars.nix` pass `nix eval`, and `nix build --dry-run` on `cestila-note` introduces no unexpected source compilations.

## Tasks
- [x] T1 (S3, inline): Extract custom packages to `pkgs/` and update `modules/core/overlays.nix`
- [x] T2 (S1-S2, S5, inline): Create `modules/options/{lib,default,legacy-vars}.nix` and update `flake.nix` `mkNixosSystem`
- [x] T3 (S4, inline): Migrate `modules/core/*` and `profiles/*` to `config.cestila`
- [x] T4 (S1-S2, S4, inline): Migrate `modules/home/*` to `osConfig.cestila`, composable bundles, and `filterPackages`
- [x] T5 (S4, inline): Migrate all 4 hosts (`hosts/*/default.nix` + `hosts/*/variables.nix`)
- [x] T6 (S6, inline): Intent-to-add new files (`git add -N`), verify all 8 hosts, `legacy-vars`, `filterPackages`, and `dry-run` build

## Log
- L1: "ya corri el rebuild pasemos a fase 2"
- L2: Verified all 8 `nixosConfigurations` (`cestila-note`, `intel`, `amd`, `nvidia`, `nvidia-laptop`, `amd-nvidia-hybrid`, `vm`, `oem`) evaluate cleanly; `legacy-vars.nix` and `filterPackages` pass `nix eval`; `cestila-note` dry-run builds 21 trivial activation/config derivations with 0 source compilations. Legacy `modules/core/{anydoc,huaweicloud-cli,openpencil,orca-ide}.nix` left unreferenced for manual removal.
