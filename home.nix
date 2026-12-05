{ ... }:
{
  imports = [
    ./modules/desktop/fcitx5
    ./modules/desktop/hyprland
    ./modules/desktop/rofi
    ./modules/programs/browsers.nix
    ./modules/programs/common.nix
    ./modules/programs/git.nix
    ./modules/programs/media.nix
    ./modules/programs/vscode.nix
    ./modules/programs/xdg.nix
    ./modules/programs/shell/common.nix
    ./modules/programs/shell/starship.nix
    ./modules/programs/shell/terminals.nix
  ];
  home.username = "cao";
  home.homeDirectory = "/home/cao";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
}
