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
  # networking.nftables = {
  #   enable = true;
  #   tables."mullvad-tailscale" = {
  #     family = "inet";
  #     content = ''
  #       chain prerouting {
  #         type filter hook prerouting priority -100; policy accept;
  #         ip saddr 100.64.0.0/10 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
  #         udp dport 41641 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
  #         # Allow incoming UDP on Tailscale port to bypass Mullvad
  #         udp dport 41641 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
  #       }
  #
  #       chain outgoing {
  #         type route hook output priority -100; policy accept;
  #         meta mark 0x80000 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
  #         ip daddr 100.64.0.0/10 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
  #         # Allow outgoing UDP from Tailscale port to bypass Mullvad
  #         udp sport 41641 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
  #         # Bypass VPN for Jellyfin (uid 146)
  #         meta skuid 146 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
  #       }
  #     '';
  #   };
  # };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.jellyfin = {
    enable = true;
    openFirewall = true;
  };
  users.users.jellyfin.uid = 146;
  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
  };

  services.tailscale.enable = true;

  services.tsnsrv = {
    enable = true;
    defaults = {
      authKeyPath = config.sops.secrets."tsnsrv-auth-key".path;
      tsnetVerbose = true;
    };
    services.jellyfin = {
      toURL = "http://127.0.0.1:8096";
    };
    services.forgejo = {
      toURL = "http://localhost:3000";
    };
  };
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

  services.forgejo = {
    enable = true;
    package = pkgs.forgejo;
    dump = {
      enable = true;
      type = "tar.zst";
    };
    settings.server = {
      DOMAIN = "forgejo.leopard-elevator.ts.net";
      HTTP_ADDR = "0.0.0.0";
      HTTP_PORT = 3000;
      ROOT_URL = "https://forgejo.leopard-elevator.ts.net/";
    };
  };

  # forgejo runs its dump to the local stateDir (so systemd-tmpfiles keeps
  # ownership and the 4w prune working on ext4), then hands the finished
  # archive off to the NAS and prunes the NAS copies itself. If the share is
  # down the archive simply stays local and gets swept up by the next
  # successful run (and nothing is pruned, since we can't see the share).
  users.users.forgejo.extraGroups = [ "nas" ];

  systemd.services.forgejo-dump.serviceConfig.ExecStartPost =
    pkgs.writeShellScript "forgejo-dump-to-nas" ''
      set -euo pipefail
      dest=/mnt/data/backups/forgejo
      keepDays=90
      ${pkgs.util-linux}/bin/mountpoint -q /mnt/data || exit 0
      ${pkgs.coreutils}/bin/mkdir -p "$dest"
      shopt -s nullglob
      for f in /var/lib/forgejo/dump/forgejo-dump-*; do
        ${pkgs.coreutils}/bin/mv -- "$f" "$dest/"
      done
      ${pkgs.findutils}/bin/find "$dest" -maxdepth 1 -type f \
        -name 'forgejo-dump-*' -mtime +"$keepDays" -delete
    '';

  networking.firewall.allowedTCPPorts = [ 3000 ];

  environment.systemPackages = with pkgs; [
    git
    jujutsu
    htop
    fish
    neovim
    sops
    forgejo
    # mullvad
    inputs.tsnsrv.packages.${pkgs.stdenv.hostPlatform.system}.tsnsrv
  ];

  programs.fish.enable = true;

  sops.secrets = {
    "jellyfin/michael_password" = {};
    "mullvad-account-number" = {};
    "tsnsrv-auth-key" = {};
  };

  # nixflix = {
  #   enable = true;
  #   mediaUsers = ["michael"];
  #
  #   mullvad = {
  #     enable = true;
  #     autoConnect = true;
  #     accountNumber = {_secret = config.sops.secrets.mullvad-account-number.path;};
  #     location = [];
  #     dns = [
  #       "94.140.14.14"
  #       "94.140.15.15"
  #       "76.76.2.2"
  #       "76.76.10.2"
  #     ];
  #     killSwitch = {
  #       enable = true;
  #       allowLan = true;
  #     };
  #   };
  # };

  system.stateVersion = "25.11";
}
