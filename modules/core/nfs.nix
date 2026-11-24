{config, ...}: let
  enableNFS = config.cestila.services.nfs.enable;
in {
  services = {
    rpcbind.enable = enableNFS;
    nfs.server.enable = enableNFS;
  };
}
