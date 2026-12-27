{
  description = "Readable NixOS configuration for chungie-laptop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
    in {
      nixosConfigurations.chungie-laptop = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./modules/system/base.nix
          ./hosts/chungie-laptop
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.mestorixx = import ./home;
          }
        ];
      };
    };
}
