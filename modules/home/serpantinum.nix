{
  pkgs,
  inputs,
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  shellRegistry = import ../options/shells.nix {inherit lib;};
  serpantinumInstalled = cfg.desktop.hyprland.enable && shellRegistry.isShellInstalled cfg.desktop "serpantinum";
  serpantinumPrimary = cfg.desktop.hyprland.enable && cfg.desktop.shell == "serpantinum";
  system = pkgs.stdenv.hostPlatform.system;
  serpantinumPkg = inputs.serpantinum.packages.${system}.default;
in {
  imports = [
    inputs.serpantinum.homeManagerModules.default
  ];

  programs.serpantinum = {
    enable = serpantinumInstalled;
    systemd = {
      enable = serpantinumInstalled;
      target = "hyprland-session.target";
    };
    package = serpantinumPkg;
  };

  systemd.user.services = lib.mkIf (serpantinumInstalled && !serpantinumPrimary) {
    serpantinum.Install.WantedBy = lib.mkForce [];
  };
}
