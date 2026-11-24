{
  config,
  lib,
  pkgs,
  host,
  options,
  ...
}: let
  hostId = config.cestila.identity.hostId;
  sec = config.cestila.security;
in {
  networking = {
    hostName = "${host}";
    inherit hostId;
    networkmanager = {
      enable = true;
      wifi.powersave = false;
      plugins = with pkgs; [
        networkmanager-l2tp
        networkmanager-openconnect
        networkmanager-openvpn
      ];
    };
    timeServers = options.networking.timeServers.default ++ ["pool.ntp.org"];
    firewall = {
      enable = sec.firewall.enable;
      allowedTCPPorts = sec.firewall.allowedTCPPorts;
      allowedUDPPorts = sec.firewall.allowedUDPPorts;
    };
  };

  services.strongswan = lib.mkIf sec.vpn.strongswan.enable {
    enable = true;
    secrets = ["ipsec.d/ipsec.nm-l2tp.secrets"];
  };

  environment.systemPackages = with pkgs; [
    networkmanagerapplet
    wireguard-tools
    openconnect
    openfortivpn
  ];
}
