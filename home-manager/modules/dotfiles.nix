{ pkgs, lib, config, ... }:

let
  # Define dotfiles directory relative to the flake root
  dotfiles = ../../dotfiles;
in
{
  # Home Manager dotfile management
  # The primary way to manage plain files is through 'home.file'.
  home.file = {};
}
