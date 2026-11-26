{
  config,
  lib,
  osConfig,
  username,
  ...
}: {
  config = lib.mkIf osConfig.cestila.desktop.hyprland.enable {
    programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        # hyprlock 0.9.7 dropped disable_loading_bar, grace and no_fade_in from [general];
        # the grace period and the fade-in are CLI flags now (see the lock_cmd fallback
        # in hypridle.nix) and the loading bar no longer exists.
        hide_cursor = true;
      };
      background = [
        {
          path = config.stylix.image;
          blur_passes = 3;
          blur_size = 8;
        }
      ];
      image = [
        {
          path = "/home/${username}/.config/face.jpg";
          size = 150;
          border_size = 4;
          border_color = "rgb(0C96F9)";
          rounding = -1; # Negative means circle
          position = "0, 200";
          halign = "center";
          valign = "center";
        }
      ];
      input-field = [
        {
          size = "200, 50";
          position = "0, -80";
          monitor = "";
          dots_center = true;
          fade_on_empty = false;
          font_color = "rgb(CFE6F4)";
          inner_color = "rgb(657DC2)";
          outer_color = "rgb(0D0E15)";
          outline_thickness = 5;
          placeholder_text = "Password...";
          shadow_passes = 2;
        }
      ];
    };
  };
  };
}
