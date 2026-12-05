{
  description = "NixOS and Home Manager configuration for cao";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "git+https://github.com/nix-community/home-manager?ref=master&shallow=1";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    codex-cli-nix = {
      # Git transport avoids GitHub API rate limits when checking for updates.
      url = "git+https://github.com/sadjow/codex-cli-nix?ref=main&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, codex-cli-nix, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          nixpkgs.overlays = [
            codex-cli-nix.overlays.default
            (import ./overlays/downloads.nix)
          ];
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.cao = import ./home.nix;
        }
      ];
    };
  };
}
