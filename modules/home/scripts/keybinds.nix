{pkgs}:
pkgs.writeShellScriptBin "list-keybinds" ''
  if pidof rofi > /dev/null; then
    pkill rofi
  fi

  msg='NOTE: Clicking with Mouse or Pressing ENTER will have NO function'
  BIND_LUA="''${XDG_CONFIG_HOME:-$HOME/.config}/hypr/lua/binds.lua"

  if [[ -f "$BIND_LUA" ]]; then
    display_keybinds=$(
      ${pkgs.gawk}/bin/awk '
        /^[[:space:]]*hl\.bind\(/ {
          line = $0
          sub(/^[[:space:]]*hl\.bind\(/, "", line)
          split_idx = index(line, ", hl.dsp.")
          if (split_idx == 0) next

          lhs = substr(line, 1, split_idx - 1)
          rhs = substr(line, split_idx + 2)

          gsub(/mod[[:space:]]*\.\.[[:space:]]*"/, "SUPER", lhs)
          gsub(/"[[:space:]]*\.\.[[:space:]]*key/, "1..0", lhs)
          gsub(/"/, "", lhs)
          gsub(/^[[:space:]]+|[[:space:]]+$/, "", lhs)
          gsub(/[[:space:]]+/, " ", lhs)

          desc = ""
          if (match(rhs, /hl\.dsp\.exec_cmd\("([^"]+)"\)/, cmd)) {
            desc = cmd[1]
          } else {
            desc = rhs
            sub(/^hl\.dsp\./, "", desc)
            sub(/[[:space:]]*,[[:space:]]*\{.*$/, "", desc)
            sub(/\(\)$/, "", desc)
          }

          if (lhs != "" && desc != "") {
            printf "%s: %s\n", lhs, desc
          }
        }
      ' "$BIND_LUA"
    )
  else
    display_keybinds="Error: Keybinds file not found at $BIND_LUA"
  fi

  printf '%s\n' "$display_keybinds" | rofi -dmenu -i -config ~/.config/rofi/config-long.rasi -mesg "$msg"
''
