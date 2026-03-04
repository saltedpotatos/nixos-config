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

  users.users.michael = {
    isNormalUser = true;
    shell = pkgs.fish;
    description = "Michael";
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      # TODO: Add your SSH public key here
      # Run `cat ~/.ssh/id_ed25519.pub` (or id_rsa.pub) on your local machine
      # e.g. "ssh-ed25519 AAAA... michael@jfsmb-nixos"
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
