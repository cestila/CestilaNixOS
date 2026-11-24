{...}: {
  cestila = {
    identity = {
      gitUsername = "CestilaNixOS OEM";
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
      displayManager = "sddm";
      cosmic.enable = false;
      hyprland = {
        enable = true;
        monitors = [
          {
            output = "Virtual-1";
            mode = "1920x1080@75";
            position = "auto";
            scale = 1;
          }
        ];
        animation = "ml4w-classic";
      };
      shell = "noctalia";
      waybar = {
        preset = ../../modules/home/waybar/waybar-dwm-2.nix;
        clock24h = false;
      };
      stylixImage = ../../wallpapers/Rainnight.jpg;
      terminal = "kitty";
      browser = "brave";
      fileManager.pcmanfm.enable = true;
    };

    services = {
      nfs.enable = true;
      printing.enable = false;
    };

    security.wheelNeedsPassword = true;

    bundles = {
      dev = {
        tui.enable = false;
        gui.enable = true;
        python.enable = false;
      };
      devops = {
        tui.enable = false;
        gui.enable = true;
      };
      homestudio = {
        enable = false;
        windowsVst = false;
      };
      comms = {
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
      antigravity.enable = false;
      helix.enable = true;
    };

    terminals = {
      alacritty.enable = true;
      wezterm.enable = true;
      ghostty.enable = true;
    };
  };
}
