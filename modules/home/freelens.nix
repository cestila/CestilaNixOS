{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  freelensLaunch = import ./scripts/freelens-launch.nix {inherit pkgs;};
in {
  config = lib.mkIf (cfg.bundles.devops.gui.enable && cfg.bundles.devops.freelens) {
    home.packages = [freelensLaunch];

    xdg.dataFile."applications/app.freelens.Freelens.desktop".source =
      pkgs.makeDesktopItem {
        name = "app.freelens.Freelens";
        desktopName = "Freelens";
        genericName = "Kubernetes IDE";
        exec = "freelens-launch %U";
        icon = "app.freelens.Freelens";
        terminal = false;
        type = "Application";
        categories = ["Development" "Network"];
        mimeTypes = ["x-scheme-handler/freelens"];
        extraConfig = {
          StartupWMClass = "app.freelens.Freelens";
          X-Flatpak = "app.freelens.Freelens";
        };
      };
  };
}
