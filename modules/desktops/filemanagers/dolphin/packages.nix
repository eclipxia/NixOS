{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.myConfig.desktops.filemanagers.dolphin.enable {
    environment.systemPackages = with pkgs.kdePackages; [
      dolphin
      dolphin-plugins # git status overlays
      kio-extras # smb, sftp, mtp
      kio-admin # open as administrator
      kio-fuse # kio paths visible to non-KDE apps
      ark # archives
      kdegraphics-thumbnailers
      ffmpegthumbs
      breeze-icons # icon theme outside Plasma
      qtwayland
    ];
  };
}
