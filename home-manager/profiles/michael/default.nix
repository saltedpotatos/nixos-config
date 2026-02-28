{ config, pkgs, lib, ... }:

 let
     dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/dotfiles";
     create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
 in

{
  imports = [
    ../../modules/fish.nix
    ../../modules/nvim.nix
    ../../modules/dotfiles.nix
    ../../modules/virt-manager.nix
    ../../modules/xdg.nix
    ./packages.nix
  ];

  home.username = "michael";
  home.homeDirectory = "/home/michael";

  # Enable bash (required)
  programs.bash = {
   enable = true;
  };

  programs.git.enable = true;

  programs.jujutsu = {
    enable= true;
    settings = {

user = {
  name = "Michael";
  email = "michael@intheopen.dev";

  };
      };


    };

  # Home Manager state version
  home.stateVersion = "25.11";
}

