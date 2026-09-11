{ ... }:

{
  # Install cifs-utils for SMB/CIFS mounting
  environment.systemPackages = [ ];

  # Ensure cifs-utils kernel module support
  boot.supportedFilesystems = [ "cifs" ];

  # Named group matching the gid forced by the CIFS mount below, so services
  # that need to write to the share can be given access via extraGroups.
  users.groups.nas.gid = 169;

  fileSystems."/mnt/data" = {
    device = "//192.168.1.99/data";
    fsType = "cifs";
    options = [
      "credentials=/etc/smb-credentials"
      "uid=1000"
      "gid=169"
      "dir_mode=0775"
      "file_mode=0664"
      "vers=3.0"
      "_netdev"
      "nofail"
    ];
  };
}
