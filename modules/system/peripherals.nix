
{ config, lib, pkgs, ... }:

{
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.enableRedistributableFirmware = true;
  boot.kernelModules = [ "btusb" ];

  # MT7925 BT USB interface sometimes fails to enumerate;
  # disabling USB autosuspend for the internal BT device can help.
  boot.kernelParams = [ "usb-core.autosuspend=-1" ];
}
