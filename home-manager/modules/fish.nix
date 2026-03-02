{ pkgs, lib, ... }:

let
  dotfiles = ../../dotfiles;
in
{
  programs.fish = {
    enable = true;

    plugins = [
      {
        name = "10-config";
        src = pkgs.fetchFromGitHub {
          owner = "oh-my-fish";
          repo = "plugin-config";
          rev = "13c424efb73b153d9b8ad92916cf51159d44099d";
          sha256 = "23hjWq1xdFs8vTv56ebD4GdhcDtcwShaRbHIehPSOXQ=";
        };
      }
      { name = "grc"; src = pkgs.fishPlugins.grc.src; }
    ];

    interactiveShellInit = ''
      set -gx XDG_DATA_DIRS "$XDG_DATA_DIRS:/usr/share:/var/lib/flatpak/exports/share:$HOME/.local/share/flatpak/exports/share"

      set PATH /home/michael/.local/bin/ $PATH

      direnv hook fish | source
    '';

    functions = {
      # Steal OMF's reload function https://github.com/oh-my-fish/oh-my-fish/blob/master/pkg/omf/functions/core/omf.reload.fish
      reload = ''
        set -q CI; and return 0

        history --save
        set -gx dirprev $dirprev
        set -gx dirnext $dirnext
        set -gx dirstack $dirstack
        set -gx fish_greeting ""

        exec fish
      '';

      # nrs = ''sudo nixos-rebuild switch'';
      #
      nrs =  ''sudo nixos-rebuild switch --flake ~/nixos-config#jfsmb-nixos'';

      nec =  ''nvim ~/nixos-config'';

      win = ''quickemu --vm ~/virtual_machines/windows-11.conf --display spice --width 1920 --height 1080'';

    };
  };


  # Utility scripts for IOMMU and USB devices
  home.file.".local/bin/ls-iommu".source = "${dotfiles}/ls-iommu";
  home.file.".local/bin/ls-usb".source = "${dotfiles}/ls-usb";

  # Fish/Shell-related packages
  home.packages = with pkgs; [
    zellij
    grc
    fishPlugins.fzf
  ];
}
