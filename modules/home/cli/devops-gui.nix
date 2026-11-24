{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../../options/lib.nix {inherit lib;};
  dbeaver-wrapped = pkgs.symlinkJoin {
    name = "dbeaver-wrapped";
    paths = [pkgs.dbeaver-bin];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/dbeaver \
        --set GDK_BACKEND x11
    '';
  };
in {
  config = lib.mkIf cfg.bundles.devops.gui.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude [
      dbeaver-wrapped
      pkgs.bruno
      pkgs.remmina
      pkgs.anydesk
    ];
  };
}
