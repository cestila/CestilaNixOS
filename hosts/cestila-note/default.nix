{...}: {
  imports = [
    ./hardware.nix
    ./host-packages.nix
    ./variables.nix
  ];

  services.resolved.enable = true;
}
