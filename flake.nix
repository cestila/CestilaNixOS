{
  description = "CestilaNixOS";

  nixConfig = {
    extra-substituters = [
      "https://hyprland.cachix.org"
      "https://nix-community.cachix.org"
      "https://cosmic.cachix.org"
    ];
    extra-trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cosmic.cachix.org-1:Dya9IyXD4xdBehWjrkPv6rtxpmMdRel02smYzA85dPE="
    ];
  };

  inputs = {
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    stylix = {
      url = "github:danth/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=latest";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Google Antigravity (IDE)
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    synfetch = {
      url = "github:SXSLVT/synfetch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    serpantinum = {
      url = "github:ilyamiro/serpantinum";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cestila-shell = {
      url = "github:cestila/cestila-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    conduit = {
      url = "github:cestila/ConduitOmniChat";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    nix-flatpak,
    serpantinum,
    sops-nix,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    username = "user";

    mkNixosSystem = {
      host ? "default",
      profile,
      hostPath ? ./hosts/${host},
      vars ? null,
      extraModules ? [],
      user ? username,
    }:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs =
          {
            inherit inputs host hostPath profile;
            username = user;
          }
          // nixpkgs.lib.optionalAttrs (vars != null) {inherit vars;};
        modules =
          [
            ./modules/core/overlays.nix
            ./profiles/${profile}
            hostPath
            nix-flatpak.nixosModules.nix-flatpak
            serpantinum.nixosModules.default
            sops-nix.nixosModules.sops
          ]
          ++ nixpkgs.lib.optional (vars != null) ./modules/options/legacy-vars.nix
          ++ extraModules;
      };

    mkNixosConfig = host: profile:
      mkNixosSystem {
        inherit host profile;
      };
  in {
    lib = {
      inherit mkNixosSystem;
    };

    nixosConfigurations = {
      cestila-note = mkNixosSystem {
        host = "cestila-note";
        profile = "intel";
        user = "cestila";
      };
      amd = mkNixosConfig "default" "amd";
      nvidia = mkNixosConfig "default" "nvidia";
      nvidia-laptop = mkNixosConfig "default" "nvidia-laptop";
      amd-nvidia-hybrid = mkNixosConfig "default" "amd-nvidia-hybrid";
      intel = mkNixosConfig "default" "intel";
      vm = mkNixosConfig "cestilanixos-24-vm" "vm";
      oem = mkNixosConfig "cestilanixos-oem" "intel";
    };

    devShells.x86_64-linux.default = let
      pkgs = nixpkgs.legacyPackages.${system};
    in
      pkgs.mkShell {
        packages = with pkgs; [
          just
          nvd
          statix
          deadnix
          alejandra
          sops
          age
          jq
        ];
      };

    formatter.x86_64-linux = nixpkgs.legacyPackages.${system}.alejandra;
  };
}
