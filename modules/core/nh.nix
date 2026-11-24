{
  config,
  pkgs,
  username,
  ...
}: let
  flakePath = config.cestila.identity.flakePath;
in {
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 5";
    };
    flake =
      if flakePath != null
      then flakePath
      else "/home/${username}/CestilaNixOS";
  };

  environment.systemPackages = with pkgs; [
    nix-output-monitor
    nvd
  ];
}
