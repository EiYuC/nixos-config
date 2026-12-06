{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nerd-fonts.symbols-only noto-fonts
    qq typora clash-verge-rev wechat zotero
  ];
  fonts.fontconfig.enable = true;
}
