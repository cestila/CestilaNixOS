{
  lib,
  osConfig,
  ...
}: {
  config = lib.mkIf osConfig.cestila.desktop.hyprland.enable {
    services = {
      hypridle = {
        enable = true;
        systemdTarget = "graphical-session.target";
        settings = {
          general = {
            # hyprlock is not launched while Dux Shell is running: DMS implements its own lock
            # screen and reacts to logind's Lock signal. Both clients bind
            # ext_session_lock_manager_v1, and Hyprland invalidates the loser's Wayland
            # objects, which killed the DMS UI with "wl_display#1: error 0: invalid object"
            # (exit 255) on every lock. See odd/tasks/dux-shell-lock-crash.md.
            # The hyprlock fallback stays for the case where DMS is not running at all: a
            # session that neither client locks would leave the screen open. The guard asks
            # systemd instead of matching a process name, because DMS reports comm
            # `.dms-wrapped` and `pgrep -x dms` never matches.
            lock_cmd = "systemctl --user is-active --quiet dms.service || { pidof hyprlock || hyprlock --grace 10; }";
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({action = \"on\"})'";
            ignore_dbus_inhibit = false;
          };
          listener = [
            # Inactividad general: bloquear sesión a los 5 minutos (300s)
            {
              timeout = 300;
              on-timeout = "loginctl lock-session";
            }
            # Inactividad general: apagar pantalla (DPMS off) a los 5.5 minutos (330s)
            # Ahorra energía del monitor/panel sin suspender el equipo ni congelar servicios de fondo.
            {
              timeout = 330;
              on-timeout = "hyprctl dispatch 'hl.dsp.dpms({action = \"off\"})'";
              on-resume = "hyprctl dispatch 'hl.dsp.dpms({action = \"on\"})'";
            }
          ];
        };
      };
    };
  };
}
