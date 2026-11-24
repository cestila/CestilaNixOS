{
  config,
  pkgs,
  ...
}: let
  printEnable = config.cestila.services.printing.enable;
in {
  services = {
    printing = {
      enable = printEnable;
      drivers = [
        pkgs.brlaser
        pkgs.cnijfilter2
        pkgs.cups-bjnp
        pkgs.gutenprint
      ];
    };
    avahi = {
      enable = printEnable;
      nssmdns4 = true;
      openFirewall = true;
    };
    ipp-usb.enable = printEnable;
  };
}
