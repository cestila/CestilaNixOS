{...}: {
  cestila = {
    identity = {
      gitUsername = "CestilaNixOS User";
      gitEmail = "";
      timeZone = "America/Argentina/Buenos_Aires";
      defaultLocale = "es_AR.UTF-8";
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
      displayManager = "tui";
      cosmic.enable = true;
      hyprland = {
        enable = true;
        monitors = [
          {
            output = "Virtual-1";
            mode = "1920x1080@60";
            position = "auto";
            scale = 1;
          }
        ];
        animation = "ml4w-classic";
      };
      shell = "serpantinum";
      waybar = {
        preset = ../../modules/home/waybar/waybar-mangowc-jak-catppuccin.nix;
        clock24h = false;
      };
      stylixImage = ../../wallpapers/cestilanixos-cyber-grid.png;
      terminal = "kitty";
      browser = "brave";
      fileManager.pcmanfm.enable = true;
    };

    services = {
      nfs.enable = true;
      printing.enable = false;
    };

    # Uses secure defaults: wheelNeedsPassword = true, ssh.enable = false, closed firewall, power.lidSwitch = "suspend"

    bundles = {
      dev = {
        tui.enable = false;
        gui.enable = false;
      };
      devops = {
        tui.enable = false;
        gui.enable = false;
      };
      homestudio = {
        enable = false;
        windowsVst = false;
      };
      comms = {
        conduit.enable = false;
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
      zed.enable = true;
    };

    terminals = {
      tmux.enable = true;
    };
  };
}
