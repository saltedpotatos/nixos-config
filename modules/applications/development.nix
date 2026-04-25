{ config, lib, pkgs, ... }:

{
  # Programming languages and compilers
  # programs.java.enable = true;

  # Enable GPG agent (SSH support disabled - using 1Password SSH agent instead)
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = false;
  };

  # Enable MTR (network diagnostic tool)
  programs.mtr.enable = true;

  # Make native libraries discoverable by pkg-config (needed for Flutter Linux builds)
  environment.sessionVariables.PKG_CONFIG_PATH = "${pkgs.libsecret.dev}/lib/pkgconfig";

  # Development tools, languages, and utilities
  environment.systemPackages = with pkgs; [
    # Editors
    vim
    kdePackages.kate

    # Languages and compilers
    gcc-unwrapped
    gnumake

    # Version control
    git

    # Nix tools
    nurl           # Generate Nix fetcher calls from URLs
    nix-search-cli # Search Nix packages from CLI

    # CLI utilities
    wget
    file
    jq       # JSON processor
    ripgrep  # Fast grep alternative
    fd       # Fast find alternative
    tldr     # Simplified man pages
    fzf      # Fuzzy finder

    # Build tools
    gnupg
    multipath-tools
    parted
    busybox
    pkg-config

    # Flutter dependencies
    libsecret
  ];
}
