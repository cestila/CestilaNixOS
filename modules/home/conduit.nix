{
  pkgs,
  inputs,
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../options/lib.nix {inherit lib;};
  system = pkgs.stdenv.hostPlatform.system;
  conduitPkg = inputs.conduit.packages.${system}.default;
  conduitdPkg = inputs.conduit.packages.${system}.conduitd;
in {
  config = lib.mkIf cfg.bundles.comms.conduit.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude [
      conduitPkg
      conduitdPkg
    ];
  };
}
