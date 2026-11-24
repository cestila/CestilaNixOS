{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption mkOption types;
  cfg = config.cestila;
  optLib = import ./lib.nix {inherit lib;};
  shellRegistry = import ./shells.nix {inherit lib;};
  # Auto-coherence priority sits between mkOption default (1500) and mkDefault (1000),
  # allowing legacy-vars (mkDefault) and explicit host settings (100) to override cleanly.
  mkAutoCoherence = lib.mkOverride 1200;
in {
  options.cestila = {
    identity = {
      gitUsername = mkOption {
        type = types.str;
        default = "CestilaNixOS User";
        description = "User display name and git user description.";
      };
      gitEmail = mkOption {
        type = types.str;
        default = "";
        description = "User email metadata.";
      };
      timeZone = mkOption {
        type = types.str;
        default = "America/Argentina/Buenos_Aires";
        description = "System timezone.";
      };
      defaultLocale = mkOption {
        type = types.str;
        default = "es_AR.UTF-8";
        description = "System default locale.";
      };
      keyboardLayout = mkOption {
        type = types.str;
        default = "es";
        description = "XKB keyboard layout.";
      };
      keyboardVariant = mkOption {
        type = types.str;
        default = "";
        description = "XKB keyboard variant.";
      };
      consoleKeyMap = mkOption {
        type = types.str;
        default = "es";
        description = "Virtual console keymap.";
      };
      hostId = mkOption {
        type = types.str;
        default = "5ab03f50";
        description = "8-hex-digit networking.hostId (required by ZFS).";
      };
      flakePath = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Optional NH flake directory path override.";
      };
    };

    hardware = {
      intelBusId = mkOption {
        type = types.str;
        default = "PCI:1:0:0";
        description = "PCI bus ID for Intel GPU (hybrid Prime setups).";
      };
      amdgpuBusId = mkOption {
        type = types.str;
        default = "PCI:5:0:0";
        description = "PCI bus ID for AMD GPU (hybrid setups).";
      };
      nvidiaBusId = mkOption {
        type = types.str;
        default = "PCI:0:2:0";
        description = "PCI bus ID for NVIDIA GPU (hybrid setups).";
      };
    };

    desktop = {
      displayManager = mkOption {
        type = types.enum ["tui" "sddm"];
        default = "tui";
        description = "Display manager selection (ly TUI or SDDM GUI).";
      };
      cosmic.enable = mkEnableOption "COSMIC desktop environment";
      hyprland = {
        enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable Hyprland Wayland compositor and desktop tooling.";
        };
        monitors = mkOption {
          type = types.listOf (types.submodule {
            options = {
              output = mkOption {
                type = types.str;
                description = "Connector name (e.g. eDP-1, HDMI-A-1) or empty string for fallback.";
              };
              mode = mkOption {
                type = types.str;
                default = "preferred";
                description = "Monitor mode (e.g. 1920x1080@60 or preferred).";
              };
              position = mkOption {
                type = types.str;
                default = "auto";
                description = "Monitor layout position (e.g. auto or 1920x0).";
              };
              scale = mkOption {
                type = types.either types.str (types.either types.int types.float);
                default = "auto";
                description = "Display scale factor or \"auto\".";
              };
              transform = mkOption {
                type = types.nullOr types.int;
                default = null;
                description = "Optional rotation transform (0-7).";
              };
              mirror = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional output name to mirror.";
              };
              disable = mkOption {
                type = types.bool;
                default = false;
                description = "Disable this monitor output.";
              };
            };
          });
          default = [];
          description = "Declarative Hyprland monitor definitions rendered to hypr/lua/monitors.lua.";
        };
        extraMonitorSettings = mkOption {
          type = types.str;
          default = "";
          description = "Legacy monitor settings string (used as fallback when hyprland.monitors is empty).";
        };
        animation = mkOption {
          type = types.enum [
            "ml4w-classic"
            "ml4w-fast"
            "ml4w-high"
            "dynamic"
            "end4"
            "end4-slide"
            "hyde-optimized"
            "mahaveer-1"
            "mahaveer-2"
            "moving"
            "none"
          ];
          default = "ml4w-classic";
          description = "Hyprland Lua animation preset rendered to hypr/lua/animations.lua.";
        };
        animChoice = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Deprecated legacy animation module path mapped to desktop.hyprland.animation.";
        };
        overview.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable Quickshell workspace overview (qs -c overview and SUPER + Tab).";
        };
        wallpaperDaemon.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Run external awww-daemon + qs-wallpapers-restore / waypaper (auto-disabled for wallpaper-owning shells unless overridden).";
        };
        extraBindsLua = mkOption {
          type = types.lines;
          default = "";
          description = "Additional raw Lua statements appended to hypr/lua/binds.lua.";
        };
      };
      shell = mkOption {
        type = types.enum shellRegistry.shellNames;
        default = "dux-shell";
        description = "Active bar/shell implementation when Hyprland is enabled.";
      };
      extraShells = mkOption {
        type = types.listOf (types.enum shellRegistry.shellNames);
        default = [];
        description = "Additional desktop shells to pre-install for live switching with cshell.";
      };
      waybar = {
        preset = mkOption {
          type = types.path;
          default = ../home/waybar/waybar-mangowc-jak-catppuccin.nix;
          description = "Waybar preset module path (used when desktop.shell == \"waybar\").";
        };
        clock24h = mkOption {
          type = types.bool;
          default = true;
          description = "Use 24-hour clock format in Waybar presets.";
        };
      };
      stylixImage = mkOption {
        type = types.path;
        default = ../../wallpapers/cestilanixos-cyber-grid.png;
        description = "Wallpaper path used by Stylix to derive system color palette.";
      };
      terminal = mkOption {
        type = types.enum ["ghostty" "kitty" "alacritty" "wezterm"];
        default = "ghostty";
        description = "Default terminal emulator.";
      };
      browser = mkOption {
        type = types.str;
        default = "google-chrome-stable";
        description = "Default browser command used in Hyprland keybinds.";
      };
      browserPackage = mkOption {
        type = types.nullOr types.package;
        default = null;
        description = "Explicit browser package to install (null infers from desktop.browser when known).";
      };
      fileManager.pcmanfm.enable = mkOption {
        type = types.bool;
        default = true;
        description = "Install PCManFM GUI file manager and thumbnailer.";
      };
      mimeDefaultApps = mkOption {
        type = types.attrsOf (types.listOf types.str);
        default = {};
        description = "Default MIME application associations for xdg.mimeApps.";
      };
    };

    services = {
      nfs.enable = mkOption {
        type = types.bool;
        default = false;
        description = "Enable NFS server and rpcbind.";
      };
      printing.enable = mkOption {
        type = types.bool;
        default = false;
        description = "Enable CUPS printing, Avahi mDNS, and IPP-USB.";
      };
      flatpak = {
        enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable nix-flatpak declarative Flatpak support.";
        };
        updateOnActivation = mkOption {
          type = types.bool;
          default = false;
          description = "Update Flatpaks synchronously during nixos-rebuild activation (disabled by default for offline-safe, fast rebuilds).";
        };
        autoUpdateTimer.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Run a weekly systemd timer to update Flatpak apps asynchronously.";
        };
        packages = mkOption {
          type = types.listOf types.str;
          default = [];
          description = "Additional Flatpak application IDs to install.";
        };
      };
    };

    security = {
      wheelNeedsPassword = mkOption {
        type = types.bool;
        default = true;
        description = "Require password for wheel group sudo commands.";
      };
      ssh = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enable OpenSSH server with public-key authentication.";
        };
        ports = mkOption {
          type = types.listOf types.port;
          default = [22];
          description = "TCP ports where OpenSSH listens.";
        };
        openFirewall = mkOption {
          type = types.bool;
          default = true;
          description = "Open SSH ports in firewall when SSH is enabled.";
        };
      };
      firewall = {
        enable = mkOption {
          type = types.bool;
          default = true;
          description = "Enable NixOS firewall.";
        };
        allowedTCPPorts = mkOption {
          type = types.listOf types.port;
          default = [];
          description = "Allowed inbound TCP ports.";
        };
        allowedUDPPorts = mkOption {
          type = types.listOf types.port;
          default = [];
          description = "Allowed inbound UDP ports.";
        };
      };
      vpn.strongswan.enable = mkOption {
        type = types.bool;
        default = false;
        description = "Enable StrongSwan IPsec/L2TP daemon.";
      };
      allowInsecureWkhtmltopdf = mkOption {
        type = types.bool;
        default = false;
        description = "Opt-in to legacy wkhtmltopdf and EOL openssl-1.1.1w.";
      };
      sops = {
        enable = mkEnableOption "Declarative secrets via sops-nix";
        defaultSopsFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Default encrypted SOPS YAML file path.";
        };
        ageKeyFile = mkOption {
          type = types.str;
          default = "/var/lib/sops-nix/key.txt";
          description = "Path to host age private key used by sops-nix.";
        };
        sshKeyPaths = mkOption {
          type = types.listOf types.str;
          default = ["/etc/ssh/ssh_host_ed25519_key"];
          description = "SSH host private key paths converted to age keys by sops-nix.";
        };
      };
    };

    power = let
      lidActions = [
        "ignore"
        "poweroff"
        "reboot"
        "halt"
        "kexec"
        "suspend"
        "hibernate"
        "hybrid-sleep"
        "suspend-then-hibernate"
        "lock"
      ];
    in {
      lidSwitch = mkOption {
        type = types.enum lidActions;
        default = "suspend";
        description = "logind action when closing laptop lid on battery.";
      };
      lidSwitchExternalPower = mkOption {
        type = types.enum lidActions;
        default = "ignore";
        description = "logind action when closing laptop lid on AC power.";
      };
      lidSwitchDocked = mkOption {
        type = types.enum lidActions;
        default = "ignore";
        description = "logind action when closing laptop lid while docked.";
      };
      idleAction = mkOption {
        type = types.enum ["ignore" "lock" "suspend" "hibernate" "poweroff"];
        default = "ignore";
        description = "logind action after idle timeout.";
      };
    };

    bundles = {
      dev = {
        tui.enable = mkEnableOption "Terminal-first development suite";
        gui.enable = mkEnableOption "Graphical IDE development suite";
        python.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Install Python development packages and helpers.";
        };
        aiAgents = {
          enable = mkOption {
            type = types.bool;
            default = true;
            description = "Enable AI coding CLI/IDE tools inside dev bundles.";
          };
          antigravityCli = mkOption {
            type = types.bool;
            default = true;
            description = "Install google-antigravity-cli inside dev.tui.";
          };
          orcaIde = mkOption {
            type = types.bool;
            default = false;
            description = "Install orca-ide inside dev.gui.";
          };
          geminiCli = mkOption {
            type = types.bool;
            default = false;
            description = "Reserved toggle for Gemini CLI tooling.";
          };
        };
      };

      devops = {
        tui.enable = mkEnableOption "Terminal DevOps & Sysadmin suite";
        gui.enable = mkEnableOption "Graphical DevOps & Sysadmin suite";
        kubernetes = mkOption {
          type = types.bool;
          default = true;
          description = "Include Kubernetes & Helm tooling in DevOps stack.";
        };
        iac = mkOption {
          type = types.bool;
          default = true;
          description = "Include Terraform, Ansible, Vault, SOPS, and Age in DevOps stack.";
        };
        databases = mkOption {
          type = types.bool;
          default = true;
          description = "Include database CLI/TUI clients in DevOps stack.";
        };
        networkTools = mkOption {
          type = types.bool;
          default = true;
          description = "Include network diagnostics and API CLI tools in DevOps stack.";
        };
        clouds = mkOption {
          type = types.listOf (types.enum ["gcp" "aws" "azure" "firebase" "huawei"]);
          default = ["gcp" "aws" "azure" "firebase" "huawei"];
          description = "Cloud provider CLIs to include when a DevOps bundle is enabled.";
        };
        freelens = mkOption {
          type = types.bool;
          default = true;
          description = "Install Freelens Flatpak when bundles.devops.gui.enable is true.";
        };
      };

      homestudio = {
        enable = mkEnableOption "Low-latency Home Studio & audio production suite";
        windowsVst = mkEnableOption "Windows VST plugin bridge (Wine Staging + Yabridge + DXVK)";
      };

      comms = {
        conduit.enable = mkEnableOption "ConduitOmniChat client and daemon";
        discord.enable = mkOption {
          type = types.bool;
          default = false;
          description = "Install Discord desktop client.";
        };
        telegram.enable = mkOption {
          type = types.bool;
          default = false;
          description = "Install Telegram Desktop Flatpak.";
        };
        whatsapp.enable = mkOption {
          type = types.bool;
          default = false;
          description = "Install ZapZap (WhatsApp) Flatpak.";
        };
        notion.enable = mkOption {
          type = types.bool;
          default = false;
          description = "Install Notion App Enhanced.";
        };
      };

      gaming.steam.enable = mkOption {
        type = types.bool;
        default = false;
        description = "Enable Steam and Gamescope.";
      };

      reverseEngineering.enable = mkOption {
        type = types.bool;
        default = false;
        description = "Install Ghidra, GDB, and pwntools.";
      };

      localAi.ollama.enable = mkOption {
        type = types.bool;
        default = false;
        description = "Install Ollama local LLM runner.";
      };

      media.obs.enable = mkEnableOption "OBS Studio with Wayland/PipeWire plugins";
    };

    editors = {
      neovim.enable = mkOption {
        type = types.bool;
        default = true;
        description = "Install Neovim and language servers.";
      };
      vscode.enable = mkEnableOption "Visual Studio Code";
      antigravity.enable = mkEnableOption "Google Antigravity IDE";
      zed.enable = mkEnableOption "Zed editor";
      helix.enable = mkEnableOption "Evil-Helix editor and LSPs";
      doomEmacs.enable = mkEnableOption "Doom Emacs packages and installer";
    };

    terminals = {
      ghostty.enable = mkEnableOption "Ghostty terminal configuration";
      kitty.enable = mkEnableOption "Kitty terminal emulator";
      alacritty.enable = mkEnableOption "Alacritty terminal emulator";
      wezterm.enable = mkEnableOption "WezTerm terminal emulator";
      tmux.enable = mkEnableOption "Tmux terminal multiplexer";
      herdr.enable = mkEnableOption "Herdr agent multiplexer";
    };

    packages = {
      exclude = mkOption {
        type = types.listOf types.str;
        default = [];
        description = "Package names (pname) to exclude from system and home bundles.";
      };
      extraSystem = mkOption {
        type = types.listOf types.package;
        default = [];
        description = "Extra system-wide packages.";
      };
      extraHome = mkOption {
        type = types.listOf types.package;
        default = [];
        description = "Extra user Home Manager packages.";
      };
    };
  };

  config.cestila = {
    desktop.hyprland = {
      animation = lib.mkIf (cfg.desktop.hyprland.animChoice != null) (
        mkAutoCoherence (optLib.animationFromPath cfg.desktop.hyprland.animChoice)
      );
      wallpaperDaemon.enable = mkAutoCoherence (!(shellRegistry.getShell cfg.desktop.shell).ownsWallpaper);
    };

    terminals = {
      ghostty.enable = mkAutoCoherence (cfg.desktop.terminal == "ghostty");
      kitty.enable = mkAutoCoherence (cfg.desktop.terminal == "kitty");
      alacritty.enable = mkAutoCoherence (cfg.desktop.terminal == "alacritty");
      wezterm.enable = mkAutoCoherence (cfg.desktop.terminal == "wezterm");
      herdr.enable = mkAutoCoherence cfg.bundles.dev.tui.enable;
    };

    editors = {
      vscode.enable = mkAutoCoherence cfg.bundles.dev.gui.enable;
      zed.enable = mkAutoCoherence cfg.bundles.dev.gui.enable;
      antigravity.enable = mkAutoCoherence cfg.bundles.dev.gui.enable;
    };
  };
}
