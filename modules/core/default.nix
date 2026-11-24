{
  config,
  inputs,
  lib,
  ...
}: let
  cfg = config.cestila;
  shellRegistry = import ../options/shells.nix {inherit lib;};
  duxInstalled = cfg.desktop.hyprland.enable && shellRegistry.isShellInstalled cfg.desktop "dux-shell";
  duxPrimary = cfg.desktop.hyprland.enable && cfg.desktop.shell == "dux-shell";
  noctaliaInstalled = cfg.desktop.hyprland.enable && shellRegistry.isShellInstalled cfg.desktop "noctalia";
  noctaliaPrimary = cfg.desktop.hyprland.enable && cfg.desktop.shell == "noctalia";
  serpantinumInstalled = cfg.desktop.hyprland.enable && shellRegistry.isShellInstalled cfg.desktop "serpantinum";
in {
  imports = [
    ../options
    ./boot.nix
    ./flatpak.nix
    ./fonts.nix
    ./hardware.nix
    ./homestudio.nix
    ./ly.nix
    ./network.nix
    ./nfs.nix
    ./nh.nix
    ./packages.nix
    ./printing.nix
    ./quickshell.nix
    ./sddm.nix
    ./security.nix
    ./services.nix
    ./sops.nix
    ./steam.nix
    ./stylix.nix
    ./syncthing.nix
    ./system.nix
    ./pcmanfm.nix
    ./user.nix
    ./virtualisation.nix
    ./xserver.nix
    ./cachix.nix
    ./cosmic.nix
    inputs.stylix.nixosModules.stylix
  ];

  programs.serpantinum.enable = serpantinumInstalled;

  # Use native NixOS modules backed by prebuilt cached binaries in nixpkgs
  programs.dux-shell = {
    enable = duxInstalled;
    systemd = {
      enable = duxInstalled;
      target = "hyprland-session.target";
    };
  };

  programs.noctalia = {
    enable = noctaliaInstalled;
    systemd = {
      enable = noctaliaInstalled;
      target = "hyprland-session.target";
    };
    recommendedServices.enable = false;
  };

  systemd.user.services = lib.mkMerge [
    (lib.mkIf (duxInstalled && !duxPrimary) {
      dms.wantedBy = lib.mkForce [];
    })
    (lib.mkIf (noctaliaInstalled && !noctaliaPrimary) {
      noctalia.wantedBy = lib.mkForce [];
    })
  ];
}
