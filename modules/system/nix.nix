{ config, lib, pkgs, ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Workaround: sphinx-9.1.0 dropped Python 3.11 support, breaking man-db
  documentation.man.man-db.enable = false;

  # Compromise for those juicy frames
  nixpkgs.config.allowUnfree = true;

  # Optional: auto-optimize the Nix store
  nix.settings.auto-optimise-store = true;

  # Optional: automatic garbage collection
  # nix.gc = {
  #   automatic = true;
  #   dates = "weekly";
  #   options = "--delete-older-than 30d";
  # };
}
