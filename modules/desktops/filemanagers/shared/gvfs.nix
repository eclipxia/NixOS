# Trash, MTP phones, SMB/SFTP shares and mounting without root.
{ config, lib, ... }:
{
  config = lib.mkIf config.myConfig.desktops.filemanagers.anyEnabled {
    services.gvfs.enable = true;
    services.udisks2.enable = true;
  };
}
