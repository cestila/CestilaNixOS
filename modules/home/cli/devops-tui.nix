{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../../options/lib.nix {inherit lib;};
in {
  config = lib.mkIf cfg.bundles.devops.tui.enable {
    home.packages = optLib.filterPackages cfg.packages.exclude (with pkgs; [
      k9s
      ansible-navigator
      lazydocker
      lazygit
    ]);

    home.shellAliases = {
      k = "kubectl";
      kn = "kubens";
      kc = "kubectx";
      tf = "terraform";
      tg = "terragrunt";
      a = "ansible";
      ap = "ansible-playbook";
      an = "ansible-navigator";
    };
  };
}
