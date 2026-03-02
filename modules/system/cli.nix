{ config, lib, pkgs, ... }:

{
  # CLI tools and terminal utilities
  environment.systemPackages = with pkgs; [
    # Terminal emulator
    kitty

    # Clipboard tools
    xsel
    xclip
  ];
}
