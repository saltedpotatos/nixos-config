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


  # Fish/Shell-related packages
  home.packages = with pkgs; [
    zellij
    grc
    fishPlugins.fzf

    # IOMMU/VFIO diagnostic utilities
    (writeShellApplication {
      name = "ls-iommu";
      runtimeInputs = [ pciutils ];
      text = ''
        shopt -s nullglob
        for g in $(find /sys/kernel/iommu_groups/* -maxdepth 0 -type d | sort -V); do
            echo "IOMMU Group ''${g##*/}:"
            for d in "$g"/devices/*; do
                echo -e "\t$(lspci -nn -s "''${d##*/}")"
            done
        done
      '';
    })

    (writeShellApplication {
      name = "ls-usb";
      runtimeInputs = [ pciutils usbutils ];
      text = ''
        shopt -s nullglob
        lastgroup=""
        for g in $(find /sys/kernel/iommu_groups/* -maxdepth 0 -type d | sort -V); do
            for d in "$g"/devices/*; do
                if [ "''${g##*/}" != "$lastgroup" ]; then
                    echo -en "Group ''${g##*/}:\t"
                else
                    echo -en "\t\t"
                fi
                lastgroup=''${g##*/}
                lspci -nms "''${d##*/}" | awk -F'"' '{printf "[%s:%s]", $4, $6}'
                if [[ -e "$d"/reset ]]; then echo -en " [R] "; else echo -en "     "; fi
                lspci -mms "''${d##*/}" | awk -F'"' '{printf "%s %-40s %s\n", $1, $2, $6}'
                for u in "$d"/usb*/; do
                    bus=$(cat "''${u}/busnum")
                    lsusb -s "$bus": | \
                        awk '{gsub(/:/,"",$4); printf "%s|%s %s %s %s|", $6, $1, $2, $3, $4; for(i=7;i<=NF;i++){printf "%s ", $i}; printf "\n"}' | \
                        awk -F'|' '{printf "USB:\t\t[%s]\t\t %-40s %s\n", $1, $2, $3}'
                done
            done
        done
      '';
    })
  ];
}
