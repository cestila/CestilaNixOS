{
  config,
  lib,
  osConfig,
  pkgs,
  username,
  host,
  profile,
  ...
}: {
  home.packages = [
    (import ./cshell.nix {inherit pkgs lib osConfig;})
    (import ./emopicker9000.nix {inherit pkgs;})
    (import ./hm-find.nix {inherit pkgs;})
    (import ./keybinds.nix {inherit pkgs;})
    (import ./qs-keybinds.nix {inherit pkgs;})
    (import ./note.nix {inherit pkgs;})
    (import ./note-from-clipboard.nix {inherit pkgs;})
    (import ./nvidia-offload.nix {inherit pkgs;})
    (import ./rofi-launcher.nix {inherit pkgs;})
    (import ./screenshootin.nix {inherit pkgs;})
    (import ./squirtle.nix {inherit pkgs;})
    (import ./task-waybar.nix {inherit pkgs;})
    (import ./DropTerminal.nix {inherit pkgs;})
    (import ./wallsetter.nix {
      inherit pkgs;
      inherit username;
    })
    (import ./web-search.nix {inherit pkgs;})
    # Cheatsheets viewer + parser
    (import ./cheatsheets-parser.nix {inherit pkgs osConfig;})
    (import ./qs-cheatsheets.nix {inherit config pkgs osConfig;})
    (import ./docs-parser.nix {inherit pkgs osConfig;})
    # QuickShell scripts
    (import ./qs-vid-wallpapers.nix {inherit pkgs;})
    (import ./qs-vid-wallpapers-apply.nix {inherit pkgs;})
    (import ./qs-vid-wallpapers-watchdog.nix {inherit pkgs;})
    (import ./qs-wallpapers.nix {inherit pkgs;})
    (import ./qs-wallpapers-apply.nix {inherit pkgs;})
    (import ./qs-wallpapers-restore.nix {inherit pkgs;})
    (import ./qs-wlogout.nix {inherit pkgs;})
    (import ./qs-docs.nix {inherit pkgs osConfig;})
    (import ./hyprland-float-all.nix {inherit pkgs;})
    (import ./hyprland-change-layout.nix {inherit pkgs;})
    (import ./vpn-ctl.nix {inherit pkgs;})
    (import ./vpn-rofi.nix {inherit pkgs;})
    (import ./launch-nwg-menu.nix {inherit pkgs;})
    (import ./hyprland-dock.nix {inherit pkgs;})
    (import ./restart.noctalia.nix {inherit pkgs;})
    (import ./cnixcli.nix {
      inherit pkgs lib osConfig host profile;
      backupFiles = [
        ".config/mimeapps.list.backup"
        ".config/yazi/theme.toml.backup"
        ".config/gtk-3.0/gtk.css.backup"
        ".config/gtk-4.0/gtk.css.backup"
      ];
    })
  ];

  xdg.desktopEntries.dropterminal = {
    name = "Drop Terminal";
    comment = "Dropdown terminal (Hyprland)";
    exec = "DropTerminal";
    terminal = false;
    type = "Application";
    icon = "kitty";
    settings.StartupWMClass = "dropterminal";
    categories = ["System" "Utility" "TerminalEmulator"];
  };
}
