{ pkgs, lib, config, ... }:

let
  # Define dotfiles directory relative to the flake root
  dotfiles = ../../dotfiles;
in
{
  # Home Manager dotfile management
  # The primary way to manage plain files is through 'home.file'.
  home.file = {
    # Git configuration
    # ".gitconfig".source = "${dotfiles}/gitconfig";

    # KDE/Yakuake configuration
    # ".config/autostart/org.kde.yakuake.desktop".source = "${dotfiles}/yakuake_autostart";
    # ".config/autostart/nm-applet.desktop".source = "${dotfiles}/nm-applet_autostart";
    # ".config/yakuakerc".source = "${dotfiles}/yakuakerc";

  };
}
