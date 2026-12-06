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

  outputs = { nixpkgs, home-manager, codex-cli-nix, ... }:
  let
    mkHost = host: nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/${host}
        ./modules/system/system.nix
        home-manager.nixosModules.home-manager
        {
          nixpkgs.overlays = [
            codex-cli-nix.overlays.default
            (import ./overlays/downloads.nix)
          ];
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.cao.imports = [
            ./modules/programs/common.nix
            ./hosts/${host}/home.nix
          ];
        }
      ];
    };
  in
  {
    nixosConfigurations = {
      nixos = mkHost "nixos";
      server = mkHost "server";
    };

    devShells.x86_64-linux.default =
      let
        pkgs = import nixpkgs {
          system = "x86_64-linux";
          config.allowUnfree = true;
        };
        cuda = pkgs.cudaPackages_12;
      in
      (pkgs.mkShell.override { stdenv = cuda.backendStdenv; }) {
        packages = with pkgs; [ cmake ninja gdb ] ++ (with cuda; [
          cuda_nvcc cuda_gdb cuda_sanitizer_api
        ]);
        buildInputs = with cuda; [
          cuda_cudart cccl libcublas libcufft libcurand libcusolver libcusparse
        ];
        CUDA_PATH = "${cuda.cuda_nvcc}";
        CUDACXX = "${cuda.cuda_nvcc}/bin/nvcc";
        CUDAHOSTCXX = "${cuda.backendStdenv.cc}/bin/g++";
        shellHook = ''
          export LD_LIBRARY_PATH=/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
        '';
      };
  };
}
