{
  description = "My NixOS configuration";

  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com?priority=50"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Not following our nixpkgs: packages build against upstream's pin so they
    # come from the numtide cache.
    llm-agents.url = "github:numtide/llm-agents.nix";

    # Not following our nixpkgs: its uv2nix build requires the Python version
    # pinned by upstream's own nixpkgs.
    hermes-agent.url = "github:NousResearch/hermes-agent";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-unstable = {
      # Pinned: later Herdr modules need lib.hm.generators.mkImpureConfigCleanup,
      # which release-26.05 lacks. Unpin once the release branch has it.
      url = "github:nix-community/home-manager/dfadbe5162d5e86bc0808badec8f346f81b4b3f0";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    nixvim.url = "github:nix-community/nixvim/nixos-26.05";

    stylix = {
      url = "github:danth/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri.url = "github:sodiboo/niri-flake";

    dms = {
      url = "github:AvengeMedia/DankMaterialShell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nirinit = {
      url = "github:amaanq/nirinit";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      nix-darwin,
      home-manager,
      stylix,
      lanzaboote,
      ...
    }:
    let
      system = "x86_64-linux";

      pkgsUnstable = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };

      pkgsMaster = import inputs.nixpkgs-master {
        inherit system;
        config.allowUnfree = true;
      };

      pkgsUnstableDarwin = import inputs.nixpkgs-unstable {
        system = "aarch64-darwin";
        config.allowUnfree = true;
      };

      pkgsMasterDarwin = import inputs.nixpkgs-master {
        system = "aarch64-darwin";
        config.allowUnfree = true;
      };

      mkHost =
        {
          hostname,
          extraModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;

          specialArgs = {
            inherit inputs pkgsUnstable;
          };

          modules = [
            ./hosts/${hostname}
            home-manager.nixosModules.home-manager
            stylix.nixosModules.stylix
          ]
          ++ extraModules
          ++ [
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.backupFileExtension = "before-home-manager";

              home-manager.extraSpecialArgs = {
                inherit inputs pkgsUnstable pkgsMaster;
              };

              # Packages shared by every host live in ./modules/home.
              # Host-specific Home Manager settings live in ./hosts/<hostname>/home.nix.
              home-manager.users.leonl.imports = [
                ./modules/home
                ./modules/home/platforms/linux.nix
                ./hosts/${hostname}/home.nix
              ];
            }
          ];
        };
    in
    {
      checks = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          capture-tests = pkgs.runCommand "capture-tests" {
            nativeBuildInputs = [ pkgs.python3 ];
          } ''
            python3 -B -m unittest discover -s ${./modules/home/programs/capture} -v
            touch "$out"
          '';
        }
      );

      nixosConfigurations = {
        lsy-vm = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            inputs.microvm.nixosModules.microvm
            ./hosts/lsy-vm
          ];
        };

        desktop = mkHost {
          hostname = "desktop";

          extraModules = [
            lanzaboote.nixosModules.lanzaboote
          ];
        };

        framework = mkHost {
          hostname = "framework";
        };

        dev-nix = mkHost {
          hostname = "dev-nix";
        };

      };

      darwinConfigurations.mac = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";

        specialArgs = {
          inherit inputs;
        };

        modules = [
          ./hosts/mac

          home-manager.darwinModules.home-manager

          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            home-manager.backupFileExtension = "before-home-manager";

            home-manager.extraSpecialArgs = {
              inherit inputs;
              pkgsUnstable = pkgsUnstableDarwin;
              pkgsMaster = pkgsMasterDarwin;
            };

            home-manager.users.leonlee.imports = [
              stylix.homeModules.stylix
              ./modules/home
              ./modules/home/platforms/macos.nix
              ./hosts/mac/home.nix
            ];
          }
        ];
      };
    };
}
