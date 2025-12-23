{ pkgs, lib, config, ... }:

let
  # Define dotfiles directory relative to the flake root
  dotfiles = ../../dotfiles;
in
{
  # # Neovim configuration
  # programs.neovim = {
  #   enable = true;
  #   defaultEditor = true;
  #   viAlias = true;
  #   vimAlias = true;
  #   vimdiffAlias = true;
  #
  #   extraPackages = with pkgs; [
  #     lua-language-server
  #     nil
  #
  #     xclip
  #     wl-clipboard
  #   ];
  #
  #   plugins = with pkgs.vimPlugins; [
  #     vim-nix
  #     {
  #       plugin = gruvbox-nvim;
  #       config = "colorscheme gruvbox";
  #     }
  #     mini-surround
  #     nvim-cmp
  #     harpoon2
  #     {
  #     plugin = mini-files;
  #     type = "lua";
  #     # config = "function()\nrequire(\"mini.files\").open(vim.api.nvim_buf_get_name(0), true)\nend";
  #     }
  #   ];
  #
  #   extraLuaConfig = ''
  #        vim.g.mapleader = " "
  #        vim.g.maplocalleader = " "
  #
  #        vim.o.clipboard = "unnamedplus"
  #
  #        vim.o.number = true
  #        -- vim.o.relativenumber = true
  #
  #        vim.o.signcolumn = "yes"
  #
  #        vim.o.tabstop = 4
  #        vim.o.shiftwidth = 4
  #
  #        vim.o.updatetime = 50
  #
  #        vim.o.termguicolors = true
  #     '';
  # };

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
