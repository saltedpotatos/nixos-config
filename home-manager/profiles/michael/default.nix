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

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks."*".extraOptions.IdentityAgent = "~/.1password/agent.sock";
  };

  programs.jujutsu = {
    enable= true;
    settings = {

user = {
  name = "Michael";
  email = "michael@intheopen.dev";

  };
      templates = {
        draft_commit_description = ''
          concat(
            coalesce(description, default_commit_description, "\n"),
            surround(
              "\nJJ: This commit contains the following changes:\n", "",
              indent("JJ:     ", diff.stat(72)),
            ),
            "\nJJ: ignore-rest\n",
            diff.git(),
          )
        '';
      };

      # [[--scope]] becomes a list of attrsets
      "--scope" = [
        {
          "--when".commands = [ "status" ];
          ui.paginate = "never";
        }
      ];

      };


    };

  # Home Manager state version
  home.stateVersion = "25.11";
}

