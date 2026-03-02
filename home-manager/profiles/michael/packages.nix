{ pkgs, lib, inputs, ... }:
let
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
  home.packages = with pkgs; [
    # Development tools
    direnv
    devenv
    inputs.claude-code.packages.${pkgs.system}.default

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

  programs.firefox = {
    enable = true;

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

  #
  # programs._1password.enable = true;
  # programs._1password-gui = {
  #   enable = true;
  #   # Certain features, including CLI integration and system authentication support,
  #   # require enabling PolKit integration on some desktop environments (e.g. Plasma).
  #   polkitPolicyOwners = [ "michael" ];
  # };

}


