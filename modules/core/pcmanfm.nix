{
  config,
  pkgs,
  lib,
  ...
}: let
  pcmanfmEnable = config.cestila.desktop.fileManager.pcmanfm.enable;
in {
  environment.systemPackages = lib.optionals pcmanfmEnable (with pkgs; [
    pcmanfm
    ffmpegthumbnailer # Video / Image Preview
  ]);
}
