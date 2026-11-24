{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../../options/lib.nix {inherit lib;};
in {
  config = lib.mkIf cfg.editors.neovim.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude (with pkgs; [
      neovim
      ripgrep
      fd
      gcc
      gnumake
      unzip
      nodejs
      lua-language-server
      stylua
      nil
      alejandra
      glow
      mdcat
      mermaid-cli
      phpactor
      pyright
      gopls
      delve
      gotools
      golangci-lint
      typescript-language-server
      vscode-langservers-extracted
      vue-language-server
      terraform-ls
      ansible-language-server
      dockerfile-language-server
      helm-ls
    ]);
  };
}
