{
  config,
  profile,
  ...
}: let
  sec = config.cestila.security;
  pwr = config.cestila.power;
in {
  services = {
    upower.enable = true;
    libinput.enable = true;
    fstrim.enable = true;
    gvfs.enable = true;
    envfs = {
      enable = true;
      extraFallbackPathCommands = ''
        ln -s /run/current-system/sw/bin/setpriv $out/setpriv
      '';
    };
    power-profiles-daemon.enable = true;
    openssh = {
      enable = sec.ssh.enable;
      openFirewall = sec.ssh.openFirewall;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
      };
      ports = sec.ssh.ports;
    };
    blueman.enable = true;
    gnome.gnome-keyring.enable = true;

    smartd = {
      enable = profile != "vm";
      autodetect = true;
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
      extraConfig.pipewire."90-disable-bell" = {
        "context.properties" = {
          "module.x11.bell" = false;
        };
      };
    };
    ollama = {
      enable = false; # On-demand: run manually when needed via 'ollama serve'
    };

    logind.settings.Login = {
      HandleLidSwitch = pwr.lidSwitch;
      HandleLidSwitchExternalPower = pwr.lidSwitchExternalPower;
      HandleLidSwitchDocked = pwr.lidSwitchDocked;
      IdleAction = pwr.idleAction;
    };
  };
}
