{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system.nix
    ../../modules/nix-proxy.nix
    ../../modules/desktop.nix
    ../../modules/input-method.nix
    ../../modules/i3.nix
    ../../modules/hyprland.nix
    ../../modules/power.nix
  ];
  networking.hostName = "nixos";
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  # Start Windows through its firmware entry to preserve BitLocker TPM measurements.
  boot.loader.systemd-boot.rebootForBitlocker = true;
  boot.loader.timeout = 8;
  boot.loader.efi.canTouchEfiVariables = true;
  system.stateVersion = "26.05";
}
