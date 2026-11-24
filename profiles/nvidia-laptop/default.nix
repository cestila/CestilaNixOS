{config, ...}: let
  inherit (config.cestila.hardware) intelBusId nvidiaBusId;
in {
  imports = [
    ../../modules/drivers
    ../../modules/core
  ];
  # Enable GPU Drivers
  drivers.amdgpu.enable = false;
  drivers.nvidia.enable = true;
  drivers.nvidia-prime = {
    enable = true;
    intelBusID = "${intelBusId}";
    nvidiaBusID = "${nvidiaBusId}";
  };
  drivers.intel.enable = false;
  vm.guest-services.enable = false;
}
