# Dux Shell: crash on session lock

Status: fixed in `modules/home/hyprland/hypridle.nix`; verified after rebuild

## Specs
- S1: Locking the session must not terminate the Dux Shell UI. Observed failure before the fix: `wl_display#1: error 0: invalid object N` on the DMS UI child, `WARN: The Wayland connection experienced a fatal error`, `ERROR go: UI exited: exit status 255`, then `systemd` restarts `dms.service` (`Restart=on-failure`, `RestartSec=1.23`).
- S2: hypridle must not launch `hyprlock` while DMS is running. DMS owns the lock screen and reacts to logind's `Lock` signal (`INFO go: Screen lock active changed: true`); both clients bind `ext_session_lock_manager_v1`. Observed order at every crash (Hyprland 0.57.2, DMS 2.1.2, Quickshell 0.3.2): hypridle fires `loginctl lock-session`, DMS reports the lock active, hyprlock binds `ext_session_lock_manager_v1` and calls `Locking session`, DMS dies within the same second. When `dms.service` is not active, hypridle must still launch `hyprlock`, because a session nobody locks stays visible.
- S3: Everything that requests a lock keeps using `loginctl lock-session` (hypridle timeout at 300s, sleep hooks, `SUPER+ALT+L` binds), so the lock still happens through logind with DMS as the only lock client.

## Tasks
- [x] T1 (S1-S3): Guard `general.lock_cmd` in `modules/home/hyprland/hypridle.nix` with `systemctl --user is-active --quiet dms.service` and document why.

## Log
- L1: "veamos el crash de quickshell" (DMS UI exiting 255 repeatedly; recorded as out of scope in `odd/tasks/freelens-launcher-fix.md` L6).
- L2 (evidence): 6 of 6 crashes in the journal fall on the same second as `hypridle: [LOG] Idled: rule 58d78d6c8640` → `loginctl lock-session` → `hyprlock`. No crash was observed at any other time.
- L3 (evidence): `dms.service` runs `dms run --session` and is restarted by systemd after every exit, which is why the shell came back and the failure looked intermittent.
- L4 (decision): the DMS lock screen stays and hyprlock stops being spawned; a guarded hyprlock fallback remains for when DMS is not running.
- L5 (evidence): DMS cannot be detected by process name — `/proc/<pid>/comm` is `.dms-wrapped` and `pgrep -x dms` returns nothing (same for `dux-shell`/`dms-shell`), so a `pgrep` guard would always take the hyprlock branch and keep the crash. The guard uses the systemd unit instead.
- L6 (verification, after two rebuilds): with `lock_cmd=systemctl --user is-active --quiet dms.service || { pidof hyprlock || hyprlock; }` and a restarted hypridle, `loginctl lock-session` gives `Screen lock active changed: true`, `Wayland session got locked`, the DMS lock UI renders, PAM unlock succeeds, and `Screen lock active changed: false`. No `wl_display` error, `dms.service` keeps the same MainPID with `NRestarts=0`, and no `hyprlock` process was ever spawned. Cosmetic leftovers, out of scope: `Cannot open: file:///home/cestila/.face` (missing avatar) and `[WallpaperBackground] no frame swapped on eDP-1 … re-attaching surface`.
