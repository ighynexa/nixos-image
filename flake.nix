{
  description = "Minimal NixOS 26.11 QEMU image";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }: {
    nixosConfigurations.qemu = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { flakeSource = self; };
      modules = [ ./configuration.nix ];
    };
  };
}
