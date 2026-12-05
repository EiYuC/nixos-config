{ pkgs, ... }:
let
  bindWifi = pkgs.writeShellScript "bind-mediatek-usb-wifi" ''
    set -eu
    interface=/sys/bus/usb/devices/$1
    drivers=/sys/bus/usb/drivers
    ${pkgs.kmod}/bin/modprobe mt76x2u
    if [ -e "$drivers/btusb/$1" ]; then
      printf '%s\n' "$1" > "$drivers/btusb/unbind"
    fi
    if [ ! -e "$interface/driver" ]; then
      printf '0e8d 7662 ff\n' > "$drivers/mt76x2u/new_id"
    fi
    test -e "$drivers/mt76x2u/$1"
  '';
in
{
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="block", KERNEL=="sr[0-9]*", ATTRS{idVendor}=="0e8d", ATTRS{idProduct}=="2870", RUN+="${pkgs.util-linux}/bin/eject /dev/%k"
    ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_interface", ATTR{bInterfaceClass}=="ff", ATTRS{idVendor}=="0e8d", ATTRS{idProduct}=="7662", RUN+="${bindWifi} %k"
  '';
}
