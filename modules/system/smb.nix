{ ... }:

{
  # Install cifs-utils for SMB/CIFS mounting
  environment.systemPackages = [ ];

  # Ensure cifs-utils kernel module support
  boot.supportedFilesystems = [ "cifs" ];

  fileSystems."/mnt/data" = {
    device = "//192.168.1.99/data";
    fsType = "cifs";
    options = [
      "credentials=/etc/smb-credentials"
      "uid=1000"
      "gid=100"
      "vers=3.0"
      "_netdev"
      "x-systemd.automount"
      "nofail"
      "x-systemd.idle-timeout=60"
    ];
  };
}
