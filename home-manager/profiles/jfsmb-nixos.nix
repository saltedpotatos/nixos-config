{ config, pkgs, lib, inputs, ... }:

let
  dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/dotfiles";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
  lock-false = {
    Value = false;
    Status = "locked";
  };
  lock-true = {
    Value = true;
    Status = "locked";
  };
  lock-empty-string = {
    Value = "";
    Status = "locked";
  };
in

{
  imports = [
    inputs.nixvim.homeModules.nixvim
    ../modules/fish.nix
    ../modules/nvim.nix
    ../modules/dotfiles.nix
    ../modules/virt-manager.nix
    ../modules/xdg.nix
  ];

  home.username = "michael";
  home.homeDirectory = "/home/michael";

  # Let standalone `dart` find the Flutter SDK (e.g. `dart run build_runner`)
  # without going through the `flutter` wrapper.
  home.sessionVariables.FLUTTER_ROOT = "${pkgs.flutter}";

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

  home.packages = with pkgs; [
    # Development tools
    direnv
    devenv
    inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Gaming/Input utilities
    jstest-gtk
    linuxConsoleTools

    # Graphics editing
    gimp-with-plugins

    # Applications
    chromium
    libreoffice

    # Hardware utilities
    usbutils
    pciutils

    _1password-gui
    _1password-cli

  ];

  programs.direnv.enable = true;

  programs.firefox = {
    enable = true;
    configPath = "${config.xdg.configHome}/mozilla/firefox";

    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DontCheckDefaultBrowser = true;
      DisplayBookmarksToolbar = "newtab";
      DisablePocket = true;
      SearchBar = "unified";

      EnableTrackingProtection = {

   Value= true;
        Locked = true;
        Cryptomining = true;
        Fingerprinting = true;
      };

      Preferences = {
        # Privacy settings
        "extensions.pocket.enabled" = lock-false;
        "browser.newtabpage.pinned" = lock-empty-string;
        "browser.topsites.contile.enabled" = lock-false;
        "browser.newtabpage.activity-stream.showSponsored" = lock-false;
        "browser.newtabpage.activity-stream.system.showSponsored" = lock-false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = lock-false;

        # Disable "Recommended stories" and "Sponsored stories" on the New Tab page
        "browser.newtabpage.activity-stream.feeds.section.topstories" = lock-false;
        "browser.newtabpage.activity-stream.feeds.discoverystreamfeed" = lock-false; # This might be the "Popular" content
        "browser.newtabpage.activity-stream.feeds.topsites" = lock-false; # Disables popular/frequent sites

        # Disable "Suggestions from the web" in the address bar (Firefox Suggest)
        "browser.urlbar.suggest.webResults" = lock-false;
        "browser.urlbar.suggest.sponsored" = lock-false;

        # Disable general feature/extension recommendations
        "extensions.htmlaboutaddons.recommendations.enabled" = lock-false;
        "browser.discovery.enabled" = lock-false;

        # Disable Pocket integration (often tied to "Recommended stories")
        "browser.newtabpage.activity-stream.section.highlights.includePocket" = lock-false;
      };

      # Get extension IDs from about:support
      # see https://discourse.nixos.org/t/declare-firefox-extensions-and-settings/36265
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        "{d634138d-c276-4fc8-924b-40a0ea21d284}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/4546733/1password_x_password_manager-8.11.4.27.xpi";
          installation_mode = "force_installed";
        };
        "jid1-MnnxcxisBPnSXQ@jetpack" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/privacy-badger17/latest.xpi";
          installation_mode = "force_installed";
        };
	"" = {
	  install_url = "https://addons.mozilla.org/firefox/downloads/file/4614817/plasma_integration-2.1.xpi";
	  installation_mode = "force_installed";
	};
      };
    };
  };

  # Home Manager state version
  home.stateVersion = "25.11";
}
