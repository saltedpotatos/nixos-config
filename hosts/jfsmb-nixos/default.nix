{ config, pkgs, ... }:

{
  # sphinx 9.1.0 dropped Python 3.11 support but is still pulled in transitively
  # by freecad → cherrypy → inflect. Override to allow evaluation to proceed.
  # freecad transitively pulls in sphinx 9.1.0 (via cherrypy → inflect),
  # which dropped Python 3.11 support. man-db's requiredPythonModules traversal
  # forces outPath on sphinx and triggers the throw. Disable man-db caching
  # as a workaround until nixpkgs fixes the inflect/sphinx dependency.
  # 'man <cmd>' still works; only 'apropos'/'whatis' lose their index.
  documentation.man.man-db.enable = false;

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
      freecad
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
