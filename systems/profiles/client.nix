# Sapphire client profile - For systems connecting to Sapphire NAS
{ lib, self, ... }:
{
  imports = [
    self.nixosModules."admin/backup-manager"
    self.nixosModules."networking/network-mounts"
    self.nixosModules."desktop/dotfiles-sync"
    #self.nixosModules."infra/recovery-builder"
  ];
  local = {
    #recovery-builder.enable = true;
    dotfiles-sync = {
      sync.enable = true;
      maintenance = {
        enable = true;
        autoUpgrade = true;
      };
      repo = {
        enable = true;
      };
    };

    backup-manager = {
      enable = true;
      backupLocation = "/media/Backups";
      paths = [
        "/etc/ssh/ssh_host_rsa_key"
        "/etc/ssh/ssh_host_rsa_key.pub"
        "/etc/ssh/ssh_host_ed25519_key"
        "/etc/ssh/ssh_host_ed25519_key.pub"
      ];
      exclude = [
        "*/.cache"
        "*/target"
        "*/node_modules"
        "*/.direnv"
        "*/known_hosts"
        "*/config"
        "*/result"
      ];
    };

    network-mounts = {
      enable = true;
      serverIp = "192.168.1.67";
      mounts = [
        {
          shareName = "backups";
          localPath = "/media/Backups";
          noShow = true;
          options = [ "vers=3.0" ];
        }
        {
          shareName = "media";
          localPath = "/media/Media";
          options = [ "vers=3.0" ];
        }
        {
          shareName = "scratch";
          localPath = "/media/Scratch";
          options = [ "vers=3.0" ];
        }
      ];
    };
  };
}
