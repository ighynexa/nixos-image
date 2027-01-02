{
  description = "NixOS 26.11 aarch64 QEMU images";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  inputs.home-manager = {
    url = "github:nix-community/home-manager/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  inputs.dotfiles = {
    url = "github:x34-dzt/dotfiles/dce572a3c77fb64f629651fd56caa25a70ce138d";
    flake = false;
  };

  outputs = { self, nixpkgs, home-manager, dotfiles }: {
    nixosConfigurations = let
      mk = extra: nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = { flakeSource = self; inherit dotfiles; };
        modules = [ home-manager.nixosModules.home-manager ./configuration.nix ] ++ extra;
      };
    in {
      base = mk [ ];
      desktop = mk [ ./desktop.nix ];
    };
  };
}
