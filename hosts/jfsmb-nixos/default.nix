{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Hostname
  networking.hostName = "jfsmb-nixos";

  networking.networkmanager.enable = true;
  networking.nameservers = ["100.100.100.100" "1.1.1.1" "8.8.8.8"];
  networking.search = ["leopard-elevator.ts.net"];


  networking.firewall.allowedTCPPorts = [ 1884 8080 ];

  services.tailscale.enable = true;

  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "michael" ];
  };

  services.xserver.videoDrivers = [ "amdgpu" ];

  # Define user account
  users.users.michael = {
    isNormalUser = true;
    shell = pkgs.fish;
    description = "Michael";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" "gamemode" "dialout" ];
    packages = with pkgs; [
      flutter
      rustup
      ghostty
      freecad
      just
      hurl
      makemkv
    ];
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
