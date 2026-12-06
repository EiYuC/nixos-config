{ ... }:
{
  imports = [
    ../../modules/desktop/fcitx5
    ../../modules/desktop/hyprland
    ../../modules/desktop/rofi
    ../../modules/programs/browsers.nix
    ../../modules/programs/desktop.nix
    ../../modules/programs/media.nix
    ../../modules/programs/vscode.nix
    ../../modules/programs/xdg.nix
    ../../modules/programs/shell/terminals.nix
  ];
  home.stateVersion = "26.05";
}
