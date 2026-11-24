{...}: {
  cestila = {
    identity = {
      gitUsername = "Carlos Estilarte";
      gitEmail = "cestila@gmail.com";
      timeZone = "America/Argentina/Buenos_Aires";
      defaultLocale = "es_AR.UTF-8";
      flakePath = "/home/cestila/workspace/Personales/CestilaNixOS";
      keyboardLayout = "es";
      keyboardVariant = "";
      consoleKeyMap = "es";
      hostId = "5ab03f50";
    };

    hardware = {
      intelBusId = "PCI:1:0:0";
      amdgpuBusId = "PCI:5:0:0";
      nvidiaBusId = "PCI:0:2:0";
    };

    desktop = {
      displayManager = "tui"; # "tui" (ly) or "sddm"
      cosmic.enable = false;
      hyprland = {
        enable = true;
        monitors = [
          {
            output = "eDP-1";
            mode = "1920x1080@60";
            position = "auto";
            scale = 1;
          }
          {
            output = "HDMI-A-1";
            mode = "1920x1080@60";
            position = "auto";
            scale = 1;
          }
        ];
        animation = "ml4w-classic";
      };
      shell = "dux-shell"; # "dux-shell" | "serpantinum" | "cestila-shell" | "noctalia" | "ryoku" | "waybar"
      # extraShells = ["noctalia" "cestila-shell"]; # Pre-install secondary shells for live switching via `cshell switch`
      waybar = {
        preset = ../../modules/home/waybar/waybar-mangowc-jak-catppuccin.nix;
        clock24h = true;
      };
      stylixImage = ../../wallpapers/cestilanixos-cyber-grid.png;
      terminal = "ghostty"; # Auto-enables terminals.ghostty.enable
      browser = "google-chrome-stable";
      fileManager.pcmanfm.enable = true;

      mimeDefaultApps = {
        # PDFs
        "application/pdf" = ["okular.desktop"];
        "application/x-pdf" = ["okular.desktop"];
        # Web browser
        "x-scheme-handler/http" = ["google-chrome.desktop"];
        "x-scheme-handler/https" = ["google-chrome.desktop"];
        "text/html" = ["google-chrome.desktop"];
        # Files
        "inode/directory" = ["pcmanfm.desktop"];
        "text/plain" = ["code.desktop"];
        # OnlyOffice documents
        "application/msword" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.ms-word.document.macroEnabled.12" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.ms-excel" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.ms-excel.sheet.macroEnabled.12" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.ms-powerpoint" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.openxmlformats-officedocument.presentationml.presentation" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.ms-powerpoint.presentation.macroEnabled.12" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.oasis.opendocument.text" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.oasis.opendocument.spreadsheet" = ["org.onlyoffice.desktopeditors.desktop"];
        "application/vnd.oasis.opendocument.presentation" = ["org.onlyoffice.desktopeditors.desktop"];
      };
    };

    services = {
      nfs.enable = true;
      printing.enable = true;
    };

    security = {
      wheelNeedsPassword = false; # Set true to require password for sudo
      ssh.enable = true;
      firewall = {
        allowedTCPPorts = [80 443 8080 59010 59011]; # Port 22 opened via ssh.openFirewall
        allowedUDPPorts = [51820 59010 59011];
      };
      vpn.strongswan.enable = true;
    };

    power = {
      lidSwitch = "ignore"; # Keep background services alive when closing lid / locking screen
      lidSwitchExternalPower = "ignore";
      lidSwitchDocked = "ignore";
    };

    bundles = {
      dev = {
        tui.enable = true; # Auto-enables terminals.herdr.enable
        gui.enable = false;
        python.enable = true;
        # aiAgents.antigravityCli = true;
      };
      devops = {
        tui.enable = true;
        gui.enable = true;
        # Subgroup customization example:
        # clouds = ["gcp" "aws"]; # Defaults to ["gcp" "aws" "azure" "firebase" "huawei"]
        # freelens = false;
      };
      homestudio = {
        enable = true;
        windowsVst = false;
      };
      comms = {
        conduit.enable = true;
        discord.enable = true;
        telegram.enable = true;
        whatsapp.enable = true;
        notion.enable = true;
      };
      gaming.steam.enable = true;
      reverseEngineering.enable = true;
      localAi.ollama.enable = true;
    };

    editors = {
      neovim.enable = true;
      vscode.enable = false;
      antigravity.enable = false;
      zed.enable = false;
      helix.enable = false;
      doomEmacs.enable = false;
    };

    terminals = {
      tmux.enable = false;
      alacritty.enable = false;
      wezterm.enable = false;
      kitty.enable = false;
    };

    # Exclude specific packages from any enabled bundle without editing shared modules:
    # packages.exclude = ["google-antigravity-cli" "orca-ide" "anydesk"];
  };
}
