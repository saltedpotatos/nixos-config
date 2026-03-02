{ config, lib, pkgs, ... }:

{
  # Enable X server with AMD GPU drivers
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "amdgpu" ];

  # Configure X11 keymap
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents
  services.printing.enable = true;

  # Enable the OpenSSH daemon
  services.openssh.enable = true;

  # Enable GNOME Keyring for credential storage
  services.gnome.gnome-keyring.enable = true;
}
