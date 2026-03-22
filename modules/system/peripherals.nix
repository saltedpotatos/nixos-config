
{ config, lib, pkgs, ... }:

{
  hardware.bluetooth.enable = true;
  hardware.enableRedistributableFirmware = true;
  boot.kernelModules = [ "btusb" ];
}
