# Desktop pendings: hyprlock config, polkit agent, avatar, wallpaper watchdog

Status: implemented and verified after `cnixcli rebuild cestila-note`

Follow-up to `odd/tasks/dux-shell-lock-crash.md`, which listed these as out of scope.

## Specs
- S1: `hyprlock` 0.9.7 must start with a config it accepts. `[general]` keeps only `hide_cursor`; `disable_loading_bar` no longer exists, and `grace`/`no_fade_in` moved to CLI flags (`-g`, `--no-fade-in`). Verified with `WAYLAND_DISPLAY=nonexistent hyprlock`, which parses the config before failing to reach a compositor: no `config option <...> does not exist` lines.
- S2: When the active shell registers its own polkit authentication agent, `hyprpolkitagent` must not be started, so there is no `An authentication agent already exists for the given subject`. Expressed as a new `ownsPolkit` capability in `modules/options/shells.nix` (true only for `dux-shell`) and consumed by `modules/home/hyprland/exec-once.nix`.
- S3: `~/.face` must exist as an image, because Dux Shell's lock/avatar widget reads it (`Cannot open: file:///home/cestila/.face`).
- S4: The `[WallpaperBackground] no frame swapped on eDP-1 …` warning is DMS's own recovery path, not a misconfiguration: `Modules/WallpaperBackground.qml` starts a 3 s `wedgeWatchdog` per output after a frame request, logs the warning and re-attaches the surface when `qtwayland mFrameCallbackTimedOut` drops the callback. It skips locked sessions but not DPMS-off panels. Nothing to change locally.

## Tasks
- [x] T1 (S1): trim `programs.hyprlock.settings.general` in `modules/home/hyprland/hyprlock.nix` and pass `--grace 10` in the hypridle fallback so the previous grace period survives.
- [x] T2 (S2): add `ownsPolkit` to every entry of `shells.nix` and gate the `hyprpolkitagent` autostart on it.
- [x] T3 (S3): add `home.file.".face"` next to `.face.icon`/`.config/face.jpg` in `modules/home/hyprland/hyprland.nix`.
- [x] T4 (S4): document the watchdog behaviour; no code change.

## Log
- L1: "resolvamos los pendietes" (the four items reported when closing the lock crash).
- L2 (evidence): `hyprlock --help` on 0.9.7 lists `--grace [int]` and `--no-fade-in`, and the packaged sample config keeps only `hide_cursor` under `[general]`.
- L3 (evidence): `hyprpolkitagent.service` was `disabled` and only started by `exec-once.nix`, so gating the autostart is enough; after stopping it and restarting `dms.service`, the journal shows `[PolkitService] Initialized successfully` and no registration warning.
- L4 (verification): rebuild exit 0; hyprlock config clean; `~/.face` symlink present; `autostart.lua` contains only `systemctl --user restart dms.service`, no polkit line.
- L5 (verification, live prompt): with `hyprpolkitagent` inactive, `pkcheck --action-id org.freedesktop.policykit.exec --process $$ --allow-user-interaction` returns exit 0 (`polkit\56result=auth_admin`), and polkitd spawns `polkit-agent-helper@N-…-567361_…-1000.service` instances whose parent PID is `dms` and whose UID is the session user — four requests, all `Deactivated successfully`. DMS's agent mediates authentication for real; registration alone was not the whole story. `pkexec` is not setuid on this host, so it cannot be used for this test.
