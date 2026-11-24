{
  config,
  lib,
  username,
  ...
}: {
  config = lib.mkIf config.cestila.bundles.homestudio.enable {
    # Kernel and system optimizations for Audio Production / Home Studio
    boot.kernel.sysctl = {
      "vm.swappiness" = 10;
    };

    # Scope low-latency 256/48000 PipeWire quantum exclusively to Home Studio hosts
    services.pipewire = {
      extraConfig.pipewire."92-low-latency" = {
        "context.properties" = {
          "default.clock.rate" = 48000;
          "default.clock.quantum" = 256;
          "default.clock.min-quantum" = 256;
          "default.clock.max-quantum" = 256;
        };
      };
      extraConfig.pipewire-pulse."92-low-latency" = {
        context.modules = [
          {
            name = "libpipewire-module-protocol-pulse";
            args = {
              pulse.min.req = "256/48000";
              pulse.default.req = "256/48000";
              pulse.max.req = "256/48000";
              pulse.min.quantum = "256/48000";
              pulse.max.quantum = "256/48000";
            };
          }
        ];
      };
    };

    # Realtime / Low Latency limits for audio group
    security = {
      rtkit.enable = lib.mkDefault true;
      pam.loginLimits = [
        {
          domain = "@audio";
          item = "rtprio";
          type = "-";
          value = "95";
        }
        {
          domain = "@audio";
          item = "memlock";
          type = "-";
          value = "unlimited";
        }
        {
          domain = "@audio";
          item = "nice";
          type = "-";
          value = "-19";
        }
      ];
    };

    # Hardware graphics acceleration for Windows VST UIs
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    users.users.${username}.extraGroups = ["audio"];
  };
}
