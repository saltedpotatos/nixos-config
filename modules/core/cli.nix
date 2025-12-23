{ config, lib, pkgs, ... }:

{
  # CLI tools and terminal utilities
  environment.systemPackages = with pkgs; [
    # Terminal emulator
    kitty

    # Terminal utilities
    zellij
    grc

    # Clipboard tools
    xsel
    xclip

    # Fish plugin
    fishPlugins.fzf
  ];
}
