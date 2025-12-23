{ config, pkgs, lib, ... }:

 let
     dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/dotfiles";
     create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
 in

{
  imports = [
    ../../modules/fish.nix
    ../../modules/nvim.nix
    # ../../modules/hyprland.nix
    ../../modules/dotfiles.nix
    ../../modules/virt-manager.nix
    ../../modules/xdg.nix
    ./packages.nix
  ];

  home.username = "michael";
  home.homeDirectory = "/home/michael";


    xdg.configFile."nvim" = {
        source = create_symlink "${dotfiles}/nvim";
        recursive = true;
    };


  # Enable bash (required)
  programs.bash = {
  enable = true;
shellAliases = {
      nrs = "sudo nixos-rebuild switch --flake ~/nixos-dotfiles#jfsmb-nixos";
            # This works when run in terminal, but nrs alias does not?
            # sudo nixos-rebuild switch --flake ~/nixos-dotfiles#jfsmb-nixos
    };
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

