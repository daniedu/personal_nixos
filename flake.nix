{
  description = "Multi-User NixOS System";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    #nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-25.11";

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    amane-shell = {
      url = "path:/home/work/Projects/rust/amane";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Games kept in their own flakes so they can be pulled in only where used.
    dodonpachi = {
      url = "path:/home/work/Projects/nixosconfig/dodonpachi";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    horizon = {
      url = "path:/home/work/Projects/nixosconfig/horizon";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    vicinae.url = "github:vicinaehq/vicinae";

    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    late-sh = {
      url = "github:mpiorowski/late-sh";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    devenv = {
      url = "github:cachix/devenv/v2.4.0";
    };

  };

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://vicinae.cachix.org"
      "https://nvf.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
      "nvf.cachix.org-1:GMQWiUhZ6ux9D5CvFFMwnc2nFrUHTeGaXRlVBXo+naI="
    ];
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      stylix,
      mangowm,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      # Expose for `nix build .#kson-rs` / `nix build .#neo-writer`
      packages.${system} =
        let
          kson-rs = pkgs.callPackage ./packages/kson-rs.nix { };
          neo-writer = pkgs.callPackage ./packages/neo-writer.nix { };
        in
        {
          inherit kson-rs neo-writer;
          default = kson-rs;
        }
        // {
          # PICO-8 – commercial, so the archive has to be in the Nix store
          # first (see packages/pico-8.nix for the nix-prefetch-url line).
          pico-8 = pkgs.callPackage ./packages/pico-8.nix { };
        };

      devShells.${system} = {
        default = pkgs.mkShell {
          packages = with pkgs; [
            nixpkgs-fmt
            statix
            deadnix
          ];
        };
      };

      nixosConfigurations.dan = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          inputs.mangowm.nixosModules.mango
          stylix.nixosModules.stylix
          # Games now live in their own flakes. Both stay off until enabled
          # explicitly; Horizon additionally needs real Vulkan (llvmpipe here).
          inputs.dodonpachi.nixosModules.default
          inputs.horizon.nixosModules.default
          ({ lib, ... }: {
            dodonpachi.enable = lib.mkDefault false;
            horizon.enable = lib.mkDefault false;
          })
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.dan = import ./users/dan.nix;
            };
          }
          # Allow unfree packages (Steam, PICO-8, ...)
          ({ ... }: { nixpkgs.config.allowUnfree = true; })
          # Overlay for openldap to skip tests and save time
          ({ ... }: {
            nixpkgs.overlays = [
              (final: prev: {
                openldap = prev.openldap.overrideAttrs (old: {
                  doCheck = false;
                });
              })
              # Self-packaged apps (pinned manually)
              (final: prev: {
                kson-rs = final.callPackage ./packages/kson-rs.nix { };
                # nixpkgs already owns `neo` (st3w/neo Matrix rain toy) -> neo-writer
                neo-writer = final.callPackage ./packages/neo-writer.nix { };
                # PICO-8 (commercial/unfree). The purchased archive is not
                # fetched by Nix, it has to be in the store already – see
                # packages/pico-8.nix.
                pico-8 = final.callPackage ./packages/pico-8.nix { };
              })
            ];
          })
        ];
      };
    };
}
