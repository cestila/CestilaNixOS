{pkgs}:
pkgs.writeShellApplication {
  name = "freelens-launch";
  runtimeInputs = [];
  text = ''
    # Focus the running Freelens window, or launch it if not running.
    if pgrep -x freelens >/dev/null 2>&1; then
      if ! hyprctl dispatch 'hl.dsp.focus({window="class:app.freelens.Freelens"})' >/dev/null; then
        echo "freelens-launch: could not focus existing Freelens window (hyprctl missing or failed)" >&2
      fi
      exit 0
    fi
    exec flatpak run app.freelens.Freelens "$@"
  '';
}
