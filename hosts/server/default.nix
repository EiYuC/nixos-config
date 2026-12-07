{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./nvidia.nix
    ./power.nix
    ../../modules/desktop/desktop.nix
  ];

  networking.hostName = "server";
  services.tailscale.enable = true;
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 3;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  programs.nix-ld.enable = true;
  users.users.cao.shell = pkgs.bashInteractive;
  environment.systemPackages = with pkgs; [
    python3 gnumake pkg-config ripgrep fd jq curl unzip zip
  ];
  system.stateVersion = "26.05";
}
