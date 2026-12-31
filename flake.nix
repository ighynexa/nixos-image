{
  description = "NixOS QEMU image with a Hyprland desktop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    areofyl-fetch = {
      url = "github:areofyl/fetch";
      flake = false;
    };
  };

  outputs = { nixpkgs, home-manager, areofyl-fetch, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.qemu = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          areofyl-fetch-src = areofyl-fetch;
        };
        modules = [
          home-manager.nixosModules.home-manager
          ./configuration.nix
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = {
              librewolf = import ./librewolf.nix { inherit pkgs; };
            };
            home-manager.users.harshit = import ./home/harshit.nix;
          }
        ];
      };
    };
}
