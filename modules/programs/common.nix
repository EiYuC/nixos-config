{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    nerd-fonts.symbols-only noto-fonts
    libgcc libclang gcc (lib.setPrio 20 clang) binutils nodejs_26 codex qq claude-code typora clash-verge-rev fastfetch wechat zotero libpcap
  ];
  fonts.fontconfig.enable = true;
  # codex-cli-nix uses this stable path when spawning its own helper processes.
  home.file.".local/bin/codex".source = "${pkgs.codex}/bin/codex";
}
