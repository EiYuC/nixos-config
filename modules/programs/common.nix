{ lib, pkgs, ... }:
{
  imports = [
    ./git.nix
    ./shell/common.nix
    ./shell/starship.nix
  ];

  home.username = "cao";
  home.homeDirectory = "/home/cao";
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    libgcc libclang gcc (lib.setPrio 20 clang) binutils nodejs_26 codex claude-code fastfetch libpcap
  ];
  # codex-cli-nix uses this stable path when spawning its own helper processes.
  home.file.".local/bin/codex".source = "${pkgs.codex}/bin/codex";
}
