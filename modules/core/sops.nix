{
  config,
  lib,
  ...
}: let
  cfg = config.cestila.security.sops;
in {
  config = lib.mkIf cfg.enable {
    sops = {
      defaultSopsFile = lib.mkIf (cfg.defaultSopsFile != null) cfg.defaultSopsFile;
      age = {
        keyFile = cfg.ageKeyFile;
        inherit (cfg) sshKeyPaths;
        generateKey = true;
      };
    };
  };
}
