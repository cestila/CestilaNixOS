{
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../options/lib.nix {inherit lib;};
in {
  imports = [
    ./gtk.nix

    ./starship.nix
    ./zellij.nix
    ./bash.nix
    ./bashrc-personal.nix
    ./python.nix
    ./cli/bat.nix
    ./cli/btop.nix
    ./cli/bottom.nix
    ./cli/cava.nix
    ./emoji.nix
    ./eza.nix
    ./fastfetch
    ./cli/fzf.nix
    ./cli/gh.nix
    ./cli/glab.nix
    ./cli/git.nix
    ./cli/htop.nix
    ./cli/lazygit.nix
    ./obs-studio.nix
    ./editors/nano.nix
    ./editors/neovim.nix
    ./qt.nix
    ./scripts
    ./stylix.nix
    ./tealdeer.nix
    ./virtmanager.nix
    ./xdg.nix
    ./yazi
    ./zoxide.nix
    ./direnv.nix
    ./zsh

    # App bundles (each gated internally via osConfig.cestila)
    ./homestudio.nix
    ./dev-base.nix
    ./dev-tui.nix
    ./dev-gui.nix
    ./cli/devops-base.nix
    ./cli/devops-tui.nix
    ./cli/devops-gui.nix
    ./conduit.nix
    ./freelens.nix
    ./herdr.nix

    # Desktop, Hyprland, and Shells (each gated internally via osConfig.cestila)
    ./hyprland
    ./dux-shell.nix
    ./serpantinum.nix
    ./cestila-shell.nix
    ./noctalia.nix
    ./ryoku-bar
    ./waybar
    ./hide-tray-applets.nix
    ./overview.nix
    ./rofi
    ./swappy.nix
    ./swaync.nix
    ./wlogout

    # Editors (each gated internally via osConfig.cestila)
    ./editors/evil-helix.nix
    ./editors/vscode.nix
    ./editors/antigravity.nix
    ./editors/doom-emacs-install.nix
    ./editors/doom-emacs.nix
    ./editors/zed.nix

    # Terminals (each gated internally via osConfig.cestila)
    ./terminals/wezterm.nix
    ./terminals/ghostty.nix
    ./terminals/tmux.nix
    ./terminals/alacritty.nix
    ./terminals/kitty.nix
  ];

  home.packages = optLib.filterPackages cfg.packages.exclude cfg.packages.extraHome;
}
