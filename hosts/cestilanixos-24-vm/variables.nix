{...}: {
  cestila = {
    identity = {
      gitUsername = "CestilaNixOS VM";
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
      cosmic.enable = false;
      hyprland = {
        enable = true;
        animation = "ml4w-classic";
      };
      shell = "noctalia";
      waybar = {
        preset = ../../modules/home/waybar/waybar-jak-catppuccin.nix;
        clock24h = false;
      };
      stylixImage = ../../wallpapers/Rainnight.jpg;
      terminal = "kitty";
      browser = "google-chrome";
      fileManager.pcmanfm.enable = true;
    };

    services = {
      nfs.enable = true;
      printing.enable = false;
    };

    security = {
      wheelNeedsPassword = false;
      ssh.enable = true;
    };

    power.lidSwitch = "ignore";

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
      doomEmacs.enable = true;
    };

    terminals = {
      alacritty.enable = true;
      wezterm.enable = true;
      ghostty.enable = true;
    };
  };
}
