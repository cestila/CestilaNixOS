{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  optLib = import ../options/lib.nix {inherit lib;};
  pythonDevEnable = cfg.bundles.dev.python.enable;
  reEnable = cfg.bundles.reverseEngineering.enable;
in {
  config = lib.mkIf (pythonDevEnable || reEnable) {
    home.packages = optLib.filterPackages cfg.packages.exclude (
      lib.optionals pythonDevEnable (with pkgs; [
        python3Packages.pip
        python3Packages.virtualenv
        python3Packages.setuptools
        python3Packages.black
        python3Packages.flake8
        python3Packages.mypy
        python3Packages.requests
      ])
      ++ lib.optional reEnable pkgs.python3Packages.pwntools
    );

    # Add pip configuration
    home.file.".config/pip/pip.conf" = lib.mkIf pythonDevEnable {
      text = ''
        [global]
        user = true
      '';
    };

    # Set environment variables for Python development
    home.sessionVariables = lib.mkIf pythonDevEnable {
      PIP_USER = "1";
    };

    # Create a wrapper script for Weather.py to ensure it uses Python with required packages
    home.file.".local/bin/weather" = lib.mkIf pythonDevEnable {
      text = ''
        #!/bin/sh
        # Use python3 with the correct package path
        exec ${pkgs.python3.withPackages (p: [p.requests])}/bin/python3 $HOME/.config/waybar/scripts/Weather.py "$@"
      '';
      executable = true;
    };

    # Set Python path in environment
    home.sessionPath = lib.mkIf pythonDevEnable ["${pkgs.python3}/bin"];
  };
}
