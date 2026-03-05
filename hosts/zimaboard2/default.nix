{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disk-config.nix
  ];

  networking.hostName = "zimaboard2";
  networking.networkmanager.enable = true;
  networking.nameservers = [ "100.100.100.100" "1.1.1.1" "8.8.8.8" ];
  networking.search = [ "leopard-elevator.ts.net" ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
  };

  services.tailscale.enable = true;
  security.sudo.wheelNeedsPassword = false;
  users.users.michael = {
    isNormalUser = true;
    shell = pkgs.fish;
    description = "Michael";
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFSfnRej21VLWwROuaG2u4Ww04WzKP7mciBNHaS+wQoa"
    ];
  };

  environment.systemPackages = with pkgs; [
    git
    htop
    fish
  ];

  programs.fish.enable = true;

  system.stateVersion = "25.11";
}
