{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system/nix-proxy.nix
    ../../modules/system/power.nix
    ../../modules/system/mediatek-usb-wifi.nix
    ../../modules/desktop/desktop.nix
    ../../modules/desktop/input-method.nix
    ../../modules/desktop/hyprland.nix
  ];
  networking.hostName = "nixos";
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  # Start Windows through its firmware entry to preserve BitLocker TPM measurements.
  boot.loader.systemd-boot.rebootForBitlocker = true;
  boot.loader.timeout = 8;
  boot.loader.efi.canTouchEfiVariables = true;
  fonts.packages = with pkgs; [
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
  ];
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };
  users.users.cao = {
    extraGroups = [ "wireshark" ];
    shell = pkgs.fish;
  };
  system.stateVersion = "26.05";
}
