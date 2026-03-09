{ config, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disk-config.nix
    inputs.nixflix.nixosModules.default
  ];

  sops.defaultSopsFile = ./secrets.yaml;
  sops.age.keyFile = "/var/lib/sops-nix/key.txt";

  networking.hostName = "zimaboard2";
  networking.networkmanager.enable = true;
  networking.nameservers = [ "100.100.100.100" "1.1.1.1" "8.8.8.8" ];
  networking.search = [ "leopard-elevator.ts.net" ];
  networking.nftables = {
    enable = true;
    tables."mullvad-tailscale" = {
      family = "inet";
      content = ''
        chain prerouting {
          type filter hook prerouting priority -100; policy accept;
          ip saddr 100.64.0.0/10 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
          udp dport 41641 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
          # Allow incoming UDP on Tailscale port to bypass Mullvad
          udp dport 41641 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
        }

        chain outgoing {
          type route hook output priority -100; policy accept;
          meta mark 0x80000 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
          ip daddr 100.64.0.0/10 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
          # Allow outgoing UDP from Tailscale port to bypass Mullvad
          udp sport 41641 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
        }
      '';
    };
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
  };

  services.tailscale.enable = true;
  security.sudo.wheelNeedsPassword = false;
  users.users.michael = {
    isNormalUser = true;
    shell = pkgs.fish;
    description = "Michael";
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFSfnRej21VLWwROuaG2u4Ww04WzKP7mciBNHaS+wQoa"
    ];
  };

  environment.systemPackages = with pkgs; [
    git
    htop
    fish
    neovim
    sops
  ];

  programs.fish.enable = true;

  sops.secrets = {
    "sonarr/api_key" = {};
    "sonarr/password" = {};
    "radarr/api_key" = {};
    "radarr/password" = {};
    "lidarr/api_key" = {};
    "lidarr/password" = {};
    "prowlarr/api_key" = {};
    "prowlarr/password" = {};
    "indexer-api-keys/DrunkenSlug" = {};
    "indexer-api-keys/NZBFinder" = {};
    "indexer-api-keys/NzbPlanet" = {};
    "jellyfin/michael_password" = {};
    "jellyseerr/api_key" = {};
    "mullvad-account-number" = {};
    "sabnzbd/api_key" = {};
    "sabnzbd/nzb_key" = {};
    "usenet/eweka/username" = {};
    "usenet/eweka/password" = {};
    "usenet/newsgroupdirect/username" = {};
    "usenet/newsgroupdirect/password" = {};
  };

  nixflix = {
    enable = true;
    mediaDir = "/mnt/data/media";
    stateDir = "/mnt/data/.state";
    mediaUsers = ["michael"];

    theme = {
      enable = true;
      name = "overseerr";
    };

    nginx = {
      enable = true;
      addHostsEntries = true; # Disable this is you have your own DNS configuration
    };

    postgres.enable = true;

    sonarr = {
      enable = false;
      config = {
        apiKey = {_secret = config.sops.secrets."sonarr/api_key".path;};
        hostConfig.password = {_secret = config.sops.secrets."sonarr/password".path;};
      };
    };

    radarr = {
      enable = false;
      config = {
        apiKey = {_secret = config.sops.secrets."radarr/api_key".path;};
        hostConfig.password = {_secret = config.sops.secrets."radarr/password".path;};
      };
    };

    recyclarr = {
      enable = false;
      cleanupUnmanagedProfiles.enable = true;
    };

    lidarr = {
      enable = false;
      config = {
        apiKey = {_secret = config.sops.secrets."lidarr/api_key".path;};
        hostConfig.password = {_secret = config.sops.secrets."lidarr/password".path;};
      };
    };

    prowlarr = {
      enable = false;
      config = {
        apiKey = {_secret = config.sops.secrets."prowlarr/api_key".path;};
        hostConfig.password = {_secret = config.sops.secrets."prowlarr/password".path;};
        indexers = [
          {
            name = "DrunkenSlug";
            apiKey = {_secret = config.sops.secrets."indexer-api-keys/DrunkenSlug".path;};
          }
          {
            name = "NZBFinder";
            apiKey = {_secret = config.sops.secrets."indexer-api-keys/NZBFinder".path;};
          }
          {
            name = "NzbPlanet";
            apiKey = {_secret = config.sops.secrets."indexer-api-keys/NzbPlanet".path;};
          }
        ];
      };
    };

    usenetClients.sabnzbd = {
      enable = false;

      settings = {
        misc = {
          api_key = {_secret = config.sops.secrets."sabnzbd/api_key".path;};
          nzb_key = {_secret = config.sops.secrets."sabnzbd/nzb_key".path;};
        };

        servers = [
          {
            name = "Eweka";
            host = "sslreader.eweka.nl";
            port = 563;
            # Secrets use { _secret = /path; } syntax
            username = {_secret = config.sops.secrets."usenet/eweka/username".path;};
            password = {_secret = config.sops.secrets."usenet/eweka/password".path;};
            connections = 20;
            ssl = true;
            priority = 0;
            retention = 3000;
          }
          {
            name = "NewsgroupDirect";
            host = "news.newsgroupdirect.com";
            port = 563;
            username = {_secret = config.sops.secrets."usenet/newsgroupdirect/username".path;};
            password = {_secret = config.sops.secrets."usenet/newsgroupdirect/password".path;};
            connections = 10;
            ssl = true;
            priority = 1;
            optional = true;
            backup = true;
          }
        ];
      };
    };

    jellyfin = {
      enable = true;
      users = {
        michael = {
          mutable = false;
          policy.isAdministrator = true;
          password = {_secret = config.sops.secrets."jellyfin/michael_password".path;};
        };
      };
    };

    jellyseerr = {
      enable = false;
      apiKey = {_secret = config.sops.secrets."jellyseerr/api_key".path;};
    };

    mullvad = {
      enable = true;
      autoConnect = true;
      accountNumber = {_secret = config.sops.secrets.mullvad-account-number.path;};
      location = [];
      dns = [
        "94.140.14.14"
        "94.140.15.15"
        "76.76.2.2"
        "76.76.10.2"
      ];
      killSwitch = {
        enable = true;
        allowLan = true;
      };
    };
  };

  systemd.services.nixflix-setup-dirs = {
    after = [ "mnt-data.mount" ];
    requires = [ "mnt-data.mount" ];
  };

  system.stateVersion = "25.11";
}
