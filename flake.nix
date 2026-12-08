{
  description = "mikansoro system config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    really-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flox = {
      url = "github:flox/flox?ref=refs/tags/v1.19.4";
    };

    # handles .app bundle sync
    # mac-app-util = {
    #   url = "github:hraban/mac-app-util";
    #   inputs.nixpkgs.follows = "nixpkgs-unstable";
    # };

    nix-doom-emacs-unstraightened = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs.nixpkgs.follows = "";
    };

    # personal inputs
    # 
    nix-private = {
      url = "git+ssh://git@github.com/mikansoro/nix-private";
    };

    boxed = {
      url = "git+ssh://git@github.com/mikansoro/boxed";
    };

    wt = {
      url = "git+ssh://git@github.com/mikansoro/wt";
    };

    pi-llama-swap = {
      url = "github:mikansoro/pi-llama-swap";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    pi-searxng = {
      url = "github:mikansoro/pi-searxng";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    pi-cc-commands = {
      url = "github:mikansoro/pi-cc-commands";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # keep its own nixpkgs pin: needs newer rust/zig, and cachix hits depend on it
    rex-rune.url = "github:shuv1337/rex-rune";

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{
    self,
    nixpkgs,
    nixos-hardware,
    darwin,
    home-manager,
    nixpkgs-unstable,
    nix-doom-emacs-unstraightened,
    nixos-generators,
    disko,
    flox,
    # mac-app-util,
    nix-private,
    ...
  }:
    let
      lib = nixpkgs.lib;

      mLib = import ./nix/lib { inherit lib; };

      overlays = {
        unstable-packages = final: _prev: {
          unstable = import inputs.nixpkgs-unstable {
            system = final.stdenv.hostPlatform.system;
            config.allowUnfree = true;
          };
          really-unstable = import inputs.really-unstable {
            system = final.stdenv.hostPlatform.system;
            config.allowUnfree = true;
          };
        };
        custom-packages = final: prev: {
          mcp-searxng = final.callPackage ./nix/packages/mcp-searxng.nix { };
          #pi-lens = final.callPackage ./nix/packages/pi-lens.nix { };
          pi-mcp-adapter = final.callPackage ./nix/packages/pi-mcp-adapter.nix { };
        };
        pi-extensions = final: _prev: {
          piExtensions = {
            llama-swap = inputs.pi-llama-swap.packages.${final.stdenv.hostPlatform.system}.default;
            searxng = inputs.pi-searxng.packages.${final.stdenv.hostPlatform.system}.default;
            cc-commands = inputs.pi-cc-commands.packages.${final.stdenv.hostPlatform.system}.default;
            #pi-lens = final.pi-lens;
            pi-mcp-adapter = final.pi-mcp-adapter;
          };
        };
        boxed = inputs.boxed.overlays.default;
        wt = inputs.wt.overlays.default;
      };
      # genPkgsStable = system: import nixpkgs-stable {
        # inherit system;
        # config.allowUnfree = true;
      # };

      hmConfig = hostName:
        let
          configPath = ./nix/hosts + "/${hostName}/home.nix";
        in
        lib.mkMerge [
          nix-doom-emacs-unstraightened.homeModule
          configPath
        ];

      # inspired by github.com/thexyno/nixos-config
      darwinSystem = system: hostName:
        let
          configPath = ./nix/hosts + "/${hostName}/configuration.nix";
        in
          darwin.lib.darwinSystem {
            inherit system;
            specialArgs = { inherit self darwin mLib; };
            modules = [
              # Configure nixpkgs with overlays
              {
                nixpkgs.overlays = builtins.attrValues overlays;
                nixpkgs.config.allowUnfree = true;
              }
              { environment.systemPackages = [ flox.packages."aarch64-darwin".default ]; }
              ./nix/modules/mikansoro
              # mac-app-util.darwinModules.default
              home-manager.darwinModules.home-manager {
                home-manager.extraSpecialArgs = { inherit self mLib; };
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                home-manager.sharedModules = [
                  ./nix/modules/mikansoro
                  ./nix/modules/home-manager
                  nix-private.homeModule
                ];
                home-manager.users."michael.rowland" = hmConfig hostName;

                # home-manager.sharedModules = [
                #   mac-app-util.homeManagerModules.default
                # ];
              }
              configPath
            ];
          };

      # inspired by github.com/thexyno/nixos-config
      nixosServer = system: hostName:
        let
          configPath = ./nix/hosts + "/${hostName}/configuration.nix";
          specialArgs = {
            inherit self nixos-hardware mLib;
          };
        in
          nixpkgs.lib.nixosSystem {
            inherit system specialArgs;
            modules = [
              # Configure nixpkgs with overlays
              {
                nixpkgs.overlays = builtins.attrValues overlays;
                nixpkgs.config.allowUnfree = true;
              }
              { environment.systemPackages = [ flox.packages."x86_64-linux".default ]; }
              ./nix/modules/mikansoro
              ./nix/modules/nixos
              nix-private.nixosModule
              ./nix/config/modules/tty.nix
              disko.nixosModules.disko
              configPath
              home-manager.nixosModules.home-manager {
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                home-manager.sharedModules = [
                  ./nix/modules/mikansoro
                  ./nix/modules/home-manager
                  nix-private.homeModule
                ];
                home-manager.users.michael = hmConfig hostName;
                home-manager.extraSpecialArgs = {
                  inherit self mLib;
                };
              }
            ];
          };

      processConfigurations = lib.mapAttrs (name: func: func name);

    in {

      darwinConfigurations = processConfigurations {
        workMac = darwinSystem "aarch64-darwin";
      };

      nixosConfigurations = processConfigurations {
        nuzleaf = nixosServer "x86_64-linux";
        glaceon = nixosServer "x86_64-linux";
        togekiss = nixosServer "x86_64-linux";
        chikorita = nixosServer "x86_64-linux";
        michaelr-z = nixosServer "x86_64-linux";
      };

      homeConfigurations = {
        # work-mac = home-manager.lib.homeManagerConfiguration {
        #   pkgs = genPkgs "x86_64-linux";
        #   modules = [
        #     nix-doom-emacs-unstraightened.homeModule
        #     ./nix/home/work-mac
        #   ];
        # };
      };

      devShells = lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in {
          default = pkgs.mkShell {
            packages = [ pkgs.just ];
          };
        }
      );

      packages.x86_64-linux =
        let
          pkgs = import nixpkgs {
            system = "x86_64-linux";
            overlays = builtins.attrValues overlays;
            config.allowUnfree = true;
          };
        in {
          # generate a VMDK for import to xenorchestra, not vcenter
          # disables vmware guest settings, enables systemd uefi boot for xen, and xe guest utils for monitoring
          xenImage = nixos-generators.nixosGenerate {
            system = "x86_64-linux";
            inherit pkgs;
            modules = [
              {
                nixpkgs.overlays = builtins.attrValues overlays;
                nixpkgs.config.allowUnfree = true;
              }
              "${inputs.nixpkgs}/nixos/modules/virtualisation/xen-domU.nix"
              ./nix/config/modules/vmconfig.nix
              ./nix/config/modules/tty.nix
              ({ lib, ...} : {
                services.xe-guest-utilities.enable = true;
                boot.loader.systemd-boot.enable = true;
                boot.loader.efi.canTouchEfiVariables = true;
                virtualisation.vmware.guest.enable = lib.mkForce false;
              })
              # create a separate module to not have to wrap the options above in config = {}
              # best way? probably not. /shrug
              ({ config, pkgs, ...} : {
                # same derivation name as upstream vmware-image, but replace vmware with xen
                vmware.vmDerivationName = "nixos-xen-${config.system.nixos.label}-${pkgs.stdenv.hostPlatform.system}";
              })
            ];
            format = "vmware";
          };
          proxmoxImage = nixos-generators.nixosGenerate {
            system = "x86_64-linux";
            inherit pkgs;
            modules = [
              {
                nixpkgs.overlays = builtins.attrValues overlays;
                nixpkgs.config.allowUnfree = true;
              }
              ./nix/config/modules/vmconfig.nix
              ./nix/config/modules/tty.nix
            ];
            format = "proxmox";
          };
        };
    };
}
