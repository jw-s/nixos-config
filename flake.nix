{
  description = "Joel's NixOS configuration";

  inputs = {
    # Pinned to a known-good commit; bump deliberately with `nix flake update`.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    musnix = {
      url = "github:musnix/musnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, musnix, ... }: {
    nixosConfigurations.t480s = nixpkgs.lib.nixosSystem {
      modules = [
        musnix.nixosModules.musnix
        ./hosts/t480s
      ];
    };
  };
}
