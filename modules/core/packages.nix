{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.cestila;
  optLib = import ../options/lib.nix {inherit lib;};
  shellRegistry = import ../options/shells.nix {inherit lib;};
  hyprlandEnable = cfg.desktop.hyprland.enable;
  waybarInstalled = hyprlandEnable && shellRegistry.isShellInstalled cfg.desktop "waybar";
  needsCliphist = hyprlandEnable && shellRegistry.anyShellMatches cfg.desktop (s: !s.ownsClipboard);
  needsWallpaperDaemon = hyprlandEnable && cfg.desktop.hyprland.wallpaperDaemon.enable;

  # Infer browser package when desktop.browserPackage is unset
  inferredBrowserPkg =
    if cfg.desktop.browserPackage != null
    then cfg.desktop.browserPackage
    else if cfg.desktop.browser == "google-chrome-stable" || cfg.desktop.browser == "google-chrome"
    then pkgs.google-chrome
    else if cfg.desktop.browser == "brave"
    then pkgs.brave
    else if cfg.desktop.browser == "firefox"
    then pkgs.firefox
    else null;

  # Noctalia-specific companion packages (only if noctalia is installed)
  noctaliaPkgs =
    if hyprlandEnable && shellRegistry.isShellInstalled cfg.desktop "noctalia"
    then
      with pkgs; [
        matugen # color palette generator needed for noctalia
        app2unit # launcher for noctalia
        gpu-screen-recorder # screen recorder integration for noctalia
      ]
    else [];

  # Hyprland-specific packages derived from active shell capabilities
  hyprlandPkgs =
    lib.optional hyprlandEnable pkgs.nwg-displays
    ++ lib.optional needsCliphist pkgs.cliphist
    ++ lib.optionals needsWallpaperDaemon [pkgs.awww pkgs.waypaper]
    ++ lib.optionals waybarInstalled [pkgs.nwg-drawer pkgs.nwg-dock-hyprland pkgs.nwg-menu];

  optionalBundlePkgs =
    lib.optional (inferredBrowserPkg != null) inferredBrowserPkg
    ++ lib.optional cfg.bundles.comms.discord.enable pkgs.discord
    ++ lib.optional cfg.bundles.comms.notion.enable pkgs.notion-app-enhanced
    ++ lib.optional cfg.bundles.localAi.ollama.enable pkgs.ollama
    ++ lib.optionals cfg.bundles.reverseEngineering.enable [
      pkgs.ghidra
      pkgs.gdb
    ];
in {
  programs = {
    firefox.enable = false; # Firefox is not installed by default unless selected as browser
    hyprland = {
      enable = hyprlandEnable; # set this so desktop file is created
    };
    dconf.enable = true;
    seahorse.enable = true;
    fuse.userAllowOther = true;
    mtr.enable = true;
    hyprlock.enable = hyprlandEnable;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
  };

  environment.variables.EDITOR = "nano";
  environment.variables.VISUAL = "nano";

  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.permittedInsecurePackages = lib.optionals cfg.security.allowInsecureWkhtmltopdf ["openssl-1.1.1w"];

  environment.systemPackages = optLib.filterPackages cfg.packages.exclude (
    [
      inputs.synfetch.packages.${pkgs.stdenv.hostPlatform.system}.default
    ]
    ++ noctaliaPkgs
    ++ hyprlandPkgs
    ++ optionalBundlePkgs
    ++ lib.optional cfg.security.allowInsecureWkhtmltopdf pkgs.wkhtmltopdf
    ++ (with pkgs; [
      alejandra # nix formatter
      deadnix # unused Nix bindings linter
      just # declarative task runner
      statix # Nix static analysis linter
      appimage-run # Needed For AppImage Support
      brightnessctl # For Screen Brightness Control
      podman-compose # Allows Controlling Podman From A Single File
      duf # Utility For Viewing Disk Usage In Terminal
      dysk # Disk space util nice formatting
      eza # Beautiful ls Replacement
      ffmpeg # Terminal Video / Audio Editing
      file-roller # Archive Manager
      fd # find util needed for emacs but good util regardless vs. find
      gnumake # Needed for emacs
      power-profiles-daemon # needed for noctalia-shell power cycle
      mesa-demos # needed for inxi diag util
      tuigreet # The Login Manager (Sometimes Referred To As Display Manager)
      htop # Simple Terminal Based System Monitor
      eog # For Image Viewing
      inxi # CLI System Information Tool
      killall # For Killing All Instances Of Programs
      libnotify # For Notifications
      lm_sensors # Used For Getting Hardware Temps
      lshw # Detailed Hardware Information
      mdcat # CLI markdown parser
      mpv # Incredible Video Player
      ncdu # Disk Usage Analyzer With Ncurses Interface
      nixfmt # Nix Formatter
      onefetch # provides build info on current system
      pandoc # format MD to HTML for cheatsheet parser
      pavucontrol # For Editing Audio Levels & Devices
      pciutils # Collection Of Tools For Inspecting PCI Devices
      pkg-config # Wrapper Script For Allowing Packages To Get Info On Others
      playerctl # Allows Changing Media Volume Through Scripts
      ripgrep # Improved Grep
      sqlite # needed for emacs
      socat # Needed For Screenshots
      unrar # Tool For Handling .rar Files
      unzip # Tool For Handling .zip Files
      usbutils # Good Tools For USB Devices
      upower # noctalia shell battery
      uwsm # Universal Wayland Session Manager (optional must be enabled)
      v4l-utils # Used For Things Like OBS Virtual Camera
      wget # Tool For Fetching Files With Links
      wl-clipboard # Wayland clipboard utilities (wl-copy/wl-paste)
      python3 # Python 3 programming language
    ])
    ++ cfg.packages.extraSystem
  );
}
