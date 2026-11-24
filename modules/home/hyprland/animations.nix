{
  lib,
  osConfig,
  ...
}: let
  cfg = osConfig.cestila;
  presetName = cfg.desktop.hyprland.animation;

  fmtNum = n: builtins.toJSON n;

  renderCurve = c: let
    p = c.points;
    x0 = fmtNum (builtins.elemAt p 0);
    y0 = fmtNum (builtins.elemAt p 1);
    x1 = fmtNum (builtins.elemAt p 2);
    y1 = fmtNum (builtins.elemAt p 3);
  in ''hl.curve("${c.name}", { type = "bezier", points = { {${x0}, ${y0}}, {${x1}, ${y1}} } })'';

  renderAnim = a: let
    stylePart = lib.optionalString (a ? style && a.style != null) '', style = "${a.style}"'';
  in ''hl.animation({ leaf = "${a.leaf}", enabled = true, speed = ${fmtNum a.speed}, bezier = "${a.bezier}"${stylePart} })'';

  curve = name: points: {inherit name points;};
  anim = leaf: speed: bezier: style: {inherit leaf speed bezier style;};

  end4Curves = [
    (curve "linear" [0 0 1 1])
    (curve "md3_standard" [0.2 0 0 1])
    (curve "md3_decel" [0.05 0.7 0.1 1])
    (curve "md3_accel" [0.3 0 0.8 0.15])
    (curve "overshot" [0.05 0.9 0.1 1.1])
    (curve "crazyshot" [0.1 1.5 0.76 0.92])
    (curve "hyprnostretch" [0.05 0.9 0.1 1.0])
    (curve "menu_decel" [0.1 1 0 1])
    (curve "menu_accel" [0.38 0.04 1 0.07])
    (curve "easeInOutCirc" [0.85 0 0.15 1])
    (curve "easeOutCirc" [0 0.55 0.45 1])
    (curve "easeOutExpo" [0.16 1 0.3 1])
    (curve "softAcDecel" [0.26 0.26 0.15 1])
    (curve "md2" [0.4 0 0.2 1])
  ];

  windCurves = [
    (curve "wind" [0.05 0.9 0.1 1.05])
    (curve "winIn" [0.1 1.1 0.1 1.1])
    (curve "winOut" [0.3 (-0.3) 0 1])
    (curve "liner" [1 1 1 1])
  ];

  presets = {
    "ml4w-classic" = {
      enabled = true;
      curves = [(curve "myBezier" [0.05 0.9 0.1 1.05])];
      animations = [
        (anim "windows" 7 "myBezier" null)
        (anim "windowsOut" 7 "default" "popin 80%")
        (anim "border" 10 "default" null)
        (anim "borderangle" 8 "default" null)
        (anim "fade" 7 "default" null)
        (anim "workspaces" 6 "default" null)
      ];
    };

    "ml4w-fast" = {
      enabled = true;
      curves = [
        (curve "linear" [0 0 1 1])
        (curve "md3_standard" [0.2 0 0 1])
        (curve "md3_decel" [0.05 0.7 0.1 1])
        (curve "md3_accel" [0.3 0 0.8 0.15])
        (curve "overshot" [0.05 0.9 0.1 1.1])
        (curve "crazyshot" [0.1 1.5 0.76 0.92])
        (curve "hyprnostretch" [0.05 0.9 0.1 1.0])
        (curve "fluent_decel" [0.1 1 0 1])
        (curve "easeInOutCirc" [0.85 0 0.15 1])
        (curve "easeOutCirc" [0 0.55 0.45 1])
        (curve "easeOutExpo" [0.16 1 0.3 1])
      ];
      animations = [
        (anim "windows" 3 "md3_decel" "popin 60%")
        (anim "border" 10 "default" null)
        (anim "fade" 2.5 "md3_decel" null)
        (anim "workspaces" 3.5 "easeOutExpo" "slide")
        (anim "specialWorkspace" 3 "md3_decel" "slidevert")
      ];
    };

    "ml4w-high" = {
      enabled = true;
      curves = windCurves;
      animations = [
        (anim "windows" 6 "wind" "slide")
        (anim "windowsIn" 6 "winIn" "slide")
        (anim "windowsOut" 5 "winOut" "slide")
        (anim "windowsMove" 5 "wind" "slide")
        (anim "border" 1 "liner" null)
        (anim "borderangle" 30 "liner" "once")
        (anim "fade" 10 "default" null)
        (anim "workspaces" 5 "wind" null)
      ];
    };

    "dynamic" = {
      enabled = true;
      curves = windCurves;
      animations = [
        (anim "windows" 6 "wind" "slide")
        (anim "windowsIn" 6 "winIn" "slide")
        (anim "windowsOut" 5 "winOut" "slide")
        (anim "windowsMove" 5 "wind" "slide")
        (anim "border" 1 "liner" null)
        (anim "borderangle" 30 "liner" "loop")
        (anim "fade" 10 "default" null)
        (anim "workspaces" 5 "wind" null)
      ];
    };

    "end4" = {
      enabled = true;
      curves = end4Curves;
      animations = [
        (anim "windows" 3 "md3_decel" "popin 60%")
        (anim "windowsIn" 3 "md3_decel" "popin 60%")
        (anim "windowsOut" 3 "md3_accel" "popin 60%")
        (anim "border" 10 "default" null)
        (anim "fade" 3 "md3_decel" null)
        (anim "layersIn" 3 "menu_decel" "slide")
        (anim "layersOut" 1.6 "menu_accel" null)
        (anim "fadeLayersIn" 2 "menu_decel" null)
        (anim "fadeLayersOut" 4.5 "menu_accel" null)
        (anim "workspaces" 7 "menu_decel" "slide")
      ];
    };

    "end4-slide" = {
      enabled = true;
      curves = end4Curves;
      animations = [
        (anim "windows" 3 "md3_decel" "slide")
        (anim "windowsIn" 3 "md3_decel" "slide")
        (anim "windowsOut" 3 "md3_accel" "slide")
        (anim "border" 10 "default" null)
        (anim "fade" 3 "md3_decel" null)
        (anim "layersIn" 3 "menu_decel" "slide")
        (anim "layersOut" 1.6 "menu_accel" null)
        (anim "fadeLayersIn" 2 "menu_decel" null)
        (anim "fadeLayersOut" 4.5 "menu_accel" null)
        (anim "workspaces" 7 "menu_decel" "slide")
      ];
    };

    "hyde-optimized" = {
      enabled = true;
      curves = [
        (curve "wind" [0.05 0.85 0.03 0.97])
        (curve "winIn" [0.07 0.88 0.04 0.99])
        (curve "winOut" [0.20 (-0.15) 0 1])
        (curve "liner" [1 1 1 1])
        (curve "md3_standard" [0.12 0 0 1])
        (curve "md3_decel" [0.05 0.80 0.10 0.97])
        (curve "md3_accel" [0.20 0 0.80 0.08])
        (curve "overshot" [0.05 0.85 0.07 1.04])
        (curve "crazyshot" [0.1 1.22 0.68 0.98])
        (curve "hyprnostretch" [0.05 0.82 0.03 0.94])
        (curve "menu_decel" [0.05 0.82 0 1])
        (curve "menu_accel" [0.20 0 0.82 0.10])
        (curve "easeInOutCirc" [0.75 0 0.15 1])
        (curve "easeOutCirc" [0 0.48 0.38 1])
        (curve "easeOutExpo" [0.10 0.94 0.23 0.98])
        (curve "softAcDecel" [0.20 0.20 0.15 1])
        (curve "md2" [0.30 0 0.15 1])
        (curve "OutBack" [0.28 1.40 0.58 1])
      ];
      animations = [
        (anim "border" 1.6 "liner" null)
        (anim "borderangle" 82 "liner" "once")
        (anim "windowsIn" 3.2 "winIn" "slide")
        (anim "windowsOut" 2.8 "easeOutCirc" null)
        (anim "windowsMove" 3.0 "wind" "slide")
        (anim "fade" 1.8 "md3_decel" null)
        (anim "layersIn" 1.8 "menu_decel" "slide")
        (anim "layersOut" 1.5 "menu_accel" null)
        (anim "fadeLayersIn" 1.6 "menu_decel" null)
        (anim "fadeLayersOut" 1.8 "menu_accel" null)
        (anim "workspaces" 4.0 "menu_decel" "slide")
        (anim "specialWorkspace" 2.3 "md3_decel" "slidefadevert 15%")
      ];
    };

    "mahaveer-1" = {
      enabled = true;
      curves = windCurves ++ end4Curves;
      animations = [
        (anim "border" 1 "liner" null)
        (anim "borderangle" 30 "liner" "once")
        (anim "windows" 6 "wind" "slide")
        (anim "windowsIn" 6 "winIn" "slide")
        (anim "windowsOut" 5 "winOut" "slide")
        (anim "windowsMove" 5 "wind" "slide")
        (anim "fade" 3 "md3_decel" null)
        (anim "layersIn" 3 "menu_decel" "slide")
        (anim "layersOut" 1.6 "menu_accel" null)
        (anim "fadeLayersIn" 2 "menu_decel" null)
        (anim "fadeLayersOut" 4.5 "menu_accel" null)
        (anim "workspaces" 5 "wind" null)
        (anim "specialWorkspace" 3 "md3_decel" "slidevert")
      ];
    };

    "mahaveer-2" = {
      enabled = true;
      curves =
        windCurves
        ++ [
          (curve "overshot" [0.05 0.9 0.1 1.05])
          (curve "smoothOut" [0.5 0 0.99 0.99])
          (curve "smoothIn" [0.5 (-0.5) 0.68 1.5])
        ];
      animations = [
        (anim "windows" 6 "wind" "slide")
        (anim "windowsIn" 5 "winIn" "slide")
        (anim "windowsOut" 3 "smoothOut" "slide")
        (anim "windowsMove" 5 "wind" "slide")
        (anim "border" 1 "liner" null)
        (anim "borderangle" 180 "liner" "loop")
        (anim "fade" 3 "smoothOut" null)
        (anim "workspaces" 5 "overshot" null)
        (anim "workspacesIn" 5 "winIn" "slide")
        (anim "workspacesOut" 5 "winOut" "slide")
      ];
    };

    "moving" = {
      enabled = true;
      curves = [
        (curve "overshot" [0.05 0.9 0.1 1.05])
        (curve "smoothOut" [0.5 0 0.99 0.99])
        (curve "smoothIn" [0.5 (-0.5) 0.68 1.5])
      ];
      animations = [
        (anim "windows" 5 "overshot" "slide")
        (anim "windowsOut" 3 "smoothOut" null)
        (anim "windowsIn" 3 "smoothOut" null)
        (anim "windowsMove" 4 "smoothIn" "slide")
        (anim "border" 5 "default" null)
        (anim "fade" 5 "smoothIn" null)
        (anim "fadeDim" 5 "smoothIn" null)
        (anim "workspaces" 6 "default" null)
      ];
    };

    "none" = {
      enabled = false;
      curves = [];
      animations = [];
    };
  };

  preset = presets.${presetName};
  curvesLua = lib.concatMapStringsSep "\n" renderCurve preset.curves;
  animsLua = lib.concatMapStringsSep "\n" renderAnim preset.animations;
in {
  config = lib.mkIf cfg.desktop.hyprland.enable {
    xdg.configFile."hypr/lua/animations.lua".text =
      ''
        -- Animation configuration (${presetName})
        hl.config({
            animations = {
                enabled = ${lib.boolToString preset.enabled},
            },
        })
      ''
      + lib.optionalString (curvesLua != "") "\n${curvesLua}\n"
      + lib.optionalString (animsLua != "") "\n${animsLua}\n";
  };
}
