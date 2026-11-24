{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../options/lib.nix {inherit lib;};
in {
  # Fundamental development tools shared by TUI and GUI modes
  config = lib.mkIf (cfg.bundles.dev.tui.enable || cfg.bundles.dev.gui.enable) {
    home.packages = optLib.filterPackages cfg.packages.exclude (with pkgs; [
      # Runtimes & Package managers
      go
      nodejs
      python3
      uv

      # Version control & Forges
      git
      lazygit
      gh
      glab
      tea
      delta

      # Containers (Podman) & PaaS
      podman
      podman-compose
      lazydocker
      (writeShellScriptBin "dokploy" ''
        exec ${nodejs}/bin/npx --yes @dokploy/cli "$@"
      '')

      # Databases & SQL TUI clients
      postgresql
      mariadb.client
      usql
      pgcli
      mycli
      harlequin

      # Security & Vulnerability Scanning
      trivy
      semgrep
      gitleaks
      snyk

      # Essential productivity CLI tools
      jq
      yq-go
      ripgrep
      fd
      fzf
      bat
      eza
      tokei
      tree-sitter
      anydoc
      direnv
      nix-direnv
    ]);

    # PATH for user-level npm and go binaries
    home.sessionPath = [
      "$HOME/.npm-global/bin"
      "$HOME/go/bin"
    ];
  };
}
