{lib}: {
  # Filter out packages whose pname or name appears in excludeNames
  filterPackages = excludeNames: pkgsList:
    if excludeNames == []
    then pkgsList
    else
      builtins.filter (pkg: let
        pname = pkg.pname or (lib.getName pkg);
        name = lib.getName pkg;
      in
        !(builtins.elem pname excludeNames) && !(builtins.elem name excludeNames))
      pkgsList;

  # Normalize legacy shell aliases to canonical enum values
  normalizeShell = shell:
    if builtins.elem shell ["dux-shell" "dux" "dms"]
    then "dux-shell"
    else if builtins.elem shell ["cestila-shell" "cestila"]
    then "cestila-shell"
    else if builtins.elem shell ["serpantinum" "noctalia" "ryoku" "waybar"]
    then shell
    else "waybar";

  # Map legacy animChoice nix module path to typed cestila.desktop.hyprland.animation enum
  animationFromPath = path: let
    fileName = builtins.unsafeDiscardStringContext (builtins.baseNameOf (toString path));
    mapping = {
      "animations-ml4w-classic.nix" = "ml4w-classic";
      "animations-ml4w-fast.nix" = "ml4w-fast";
      "animations-ml4w-high.nix" = "ml4w-high";
      "animations-dynamic.nix" = "dynamic";
      "animations-end4.nix" = "end4";
      "animations-end4-slide.nix" = "end4-slide";
      "animations-end-slide.nix" = "end4-slide";
      "animations-hyde-optimized.nix" = "hyde-optimized";
      "animations-mahaveer-me-1.nix" = "mahaveer-1";
      "animations-mahaveer-me-2.nix" = "mahaveer-2";
      "animations-moving.nix" = "moving";
      "animations-def.nix" = "none";
    };
  in
    mapping.${fileName} or "ml4w-classic";

  # Parse legacy hyprlang `monitor = ...` lines into structured monitor objects
  parseMonitorLines = text: let
    rawLines = lib.splitString "\n" text;
    cleanLine = line: lib.strings.trim (builtins.head (lib.splitString "#" line));
    monitorLines = builtins.filter (l: builtins.match "^monitor[[:space:]]*=.*" l != null) (map cleanLine rawLines);
    parseLine = line: let
      partsEq = lib.splitString "=" line;
      rhs = lib.strings.trim (lib.concatStringsSep "=" (builtins.tail partsEq));
      fields = map lib.strings.trim (lib.splitString "," rhs);
      len = builtins.length fields;
      output =
        if len >= 1
        then builtins.elemAt fields 0
        else "";
      second =
        if len >= 2
        then builtins.elemAt fields 1
        else "";
      isDisable = second == "disable" || second == "disabled";
      mode =
        if !isDisable && second != ""
        then second
        else "preferred";
      position =
        if !isDisable && len >= 3 && (builtins.elemAt fields 2) != ""
        then builtins.elemAt fields 2
        else "auto";
      scale =
        if !isDisable && len >= 4 && (builtins.elemAt fields 3) != ""
        then builtins.elemAt fields 3
        else "auto";
      extraFields =
        if len > 4
        then lib.drop 4 fields
        else [];
      findKV = key: let
        idxs = builtins.genList (i: i) (builtins.length extraFields);
        matches = builtins.filter (i: builtins.elemAt extraFields i == key && (i + 1) < builtins.length extraFields) idxs;
      in
        if matches == []
        then null
        else builtins.elemAt extraFields ((builtins.head matches) + 1);
      transformStr = findKV "transform";
      transform =
        if transformStr != null && (builtins.match "^[0-7]$" transformStr != null)
        then lib.toInt transformStr
        else null;
      mirror = findKV "mirror";
    in {
      inherit output mode position scale transform mirror;
      disable = isDisable;
    };
  in
    map parseLine monitorLines;
}
