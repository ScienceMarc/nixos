{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    #nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs =
    inputs: with inputs; {
      #defaultPackage = home-manager.defaultPackage;
      homeConfigurations = rec {
        marc = home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = "x86_64-linux";
            config.allowUnfree = true;
          };
          extraSpecialArgs = {
            hasFingerprintReader = false;
            pkgs-unstable = import nixpkgs-unstable {
              system = "x86_64-linux";
              config.allowUnfree = true;
            };

            pkgs-master = import nixpkgs-master {
              system = "x86_64-linux";
              config.allowUnfree = true;
            };
          };
          modules = [ ./home.nix ];
        };
        "marc@marc-fw13" = marc.extendModules {
          specialArgs.hasFingerprintReader = true;
        };
      };
      nixosConfigurations = {
        "marc-fw13" = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./system/laptop.nix
            nixos-hardware.nixosModules.framework-13-7040-amd
          ];
        };
        "marc-desktop" = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";

          specialArgs = {
            pkgs-unstable = import nixpkgs-unstable {
              system = "x86_64-linux";
              config.allowUnfree = true;
            };
          };

          modules = [
            ./system/desktop.nix
            inputs.disko.nixosModules.disko
          ];
        };
      };
    };
}
