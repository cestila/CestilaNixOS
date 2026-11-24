{
  lib,
  vars,
  ...
}: let
  optLib = import ./lib.nix {inherit lib;};
  inherit (lib) mkDefault mkIf;
in {
  # Translate legacy specialArgs.vars attrsets (for external wrapper flakes) into typed cestila.* options.
  cestila = {
    identity = {
      gitUsername = mkIf (vars ? gitUsername) (mkDefault vars.gitUsername);
      gitEmail = mkIf (vars ? gitEmail) (mkDefault vars.gitEmail);
      timeZone = mkIf (vars ? timeZone) (mkDefault vars.timeZone);
      defaultLocale = mkIf (vars ? defaultLocale) (mkDefault vars.defaultLocale);
      keyboardLayout = mkIf (vars ? keyboardLayout) (mkDefault vars.keyboardLayout);
      keyboardVariant = mkIf (vars ? keyboardVariant) (mkDefault vars.keyboardVariant);
      consoleKeyMap = mkIf (vars ? consoleKeyMap) (mkDefault vars.consoleKeyMap);
      hostId = mkIf (vars ? hostId) (mkDefault vars.hostId);
      flakePath = mkIf (vars ? flakePath) (mkDefault vars.flakePath);
    };

    hardware = {
      intelBusId = mkIf (vars ? intelID) (mkDefault vars.intelID);
      amdgpuBusId = mkIf (vars ? amdgpuID) (mkDefault vars.amdgpuID);
      nvidiaBusId = mkIf (vars ? nvidiaID) (mkDefault vars.nvidiaID);
    };

    desktop = {
      displayManager = mkIf (vars ? displayManager) (mkDefault vars.displayManager);
      cosmic.enable = mkIf (vars ? cosmicEnable) (mkDefault vars.cosmicEnable);
      hyprland = {
        enable = mkIf (vars ? hyprlandEnable) (mkDefault vars.hyprlandEnable);
        extraMonitorSettings = mkIf (vars ? extraMonitorSettings) (mkDefault vars.extraMonitorSettings);
        animChoice = mkIf (vars ? animChoice) (mkDefault vars.animChoice);
      };
      shell = mkIf (vars ? barChoice) (mkDefault (optLib.normalizeShell vars.barChoice));
      waybar = {
        preset = mkIf (vars ? waybarChoice) (mkDefault vars.waybarChoice);
        clock24h = mkIf (vars ? clock24h) (mkDefault vars.clock24h);
      };
      stylixImage = mkIf (vars ? stylixImage) (mkDefault vars.stylixImage);
      terminal = mkIf (vars ? terminal) (mkDefault vars.terminal);
      browser = mkIf (vars ? browser) (mkDefault vars.browser);
      fileManager.pcmanfm.enable = mkIf (vars ? pcmanfmEnable) (mkDefault vars.pcmanfmEnable);
      mimeDefaultApps = mkIf (vars ? mimeDefaultApps) (mkDefault vars.mimeDefaultApps);
    };

    services = {
      nfs.enable = mkIf (vars ? enableNFS) (mkDefault vars.enableNFS);
      printing.enable = mkIf (vars ? printEnable) (mkDefault vars.printEnable);
    };

    security = {
      ssh.enable = mkDefault true;
      vpn.strongswan.enable = mkDefault true;
    };

    power.lidSwitch = mkDefault "ignore";

    bundles = {
      dev = {
        tui.enable = mkIf (vars ? devTuiEnable || vars ? devTUIEnable) (
          mkDefault (vars.devTuiEnable or vars.devTUIEnable)
        );
        gui.enable = mkIf (vars ? devGuiEnable || vars ? devGUIEnable) (
          mkDefault (vars.devGuiEnable or vars.devGUIEnable)
        );
        python.enable = mkIf (vars ? pythonEnable) (mkDefault vars.pythonEnable);
      };
      devops = {
        tui.enable = mkIf (vars ? devopsTuiEnable || vars ? devopsTUIEnable) (
          mkDefault (vars.devopsTuiEnable or vars.devopsTUIEnable)
        );
        gui.enable = mkIf (vars ? devopsGuiEnable || vars ? devopsGUIEnable) (
          mkDefault (vars.devopsGuiEnable or vars.devopsGUIEnable)
        );
      };
      homestudio = {
        enable = mkIf (vars ? homestudioEnable || vars ? homeStudioEnable) (
          mkDefault (vars.homestudioEnable or vars.homeStudioEnable)
        );
        windowsVst =
          mkIf (
            vars ? homestudioWindowsVstEnable || vars ? homestudioWindowsVSTEnable || vars ? homestudioWinVstEnable
          ) (
            mkDefault (vars.homestudioWindowsVstEnable or vars.homestudioWindowsVSTEnable or vars.homestudioWinVstEnable)
          );
      };
      comms = {
        conduit.enable = mkIf (vars ? conduitEnable) (mkDefault vars.conduitEnable);
        # Legacy hosts assumed these core apps were always installed globally
        discord.enable = mkDefault true;
        telegram.enable = mkDefault true;
        whatsapp.enable = mkDefault true;
        notion.enable = mkDefault true;
      };
      gaming.steam.enable = mkDefault true;
      reverseEngineering.enable = mkDefault true;
      localAi.ollama.enable = mkDefault true;
    };

    editors = {
      vscode.enable = mkIf (vars ? vscodeEnable) (mkDefault vars.vscodeEnable);
      antigravity.enable = mkIf (vars ? antigravityEnable) (mkDefault vars.antigravityEnable);
      zed.enable = mkIf (vars ? zedEnable) (mkDefault vars.zedEnable);
      helix.enable = mkIf (vars ? helixEnable) (mkDefault vars.helixEnable);
      doomEmacs.enable = mkIf (vars ? doomEmacsEnable) (mkDefault vars.doomEmacsEnable);
    };

    terminals = {
      ghostty.enable = mkIf (vars ? ghosttyEnable) (mkDefault vars.ghosttyEnable);
      kitty.enable = mkIf (vars ? kittyEnable) (mkDefault vars.kittyEnable);
      alacritty.enable = mkIf (vars ? alacrittyEnable) (mkDefault vars.alacrittyEnable);
      wezterm.enable = mkIf (vars ? weztermEnable) (mkDefault vars.weztermEnable);
      tmux.enable = mkIf (vars ? tmuxEnable) (mkDefault vars.tmuxEnable);
      herdr.enable = mkIf (vars ? herdrEnable) (mkDefault vars.herdrEnable);
    };
  };
}
