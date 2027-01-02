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
      # jar.png as the icon of jar files
      (pkgs.runCommandLocal "jar-icon" { } ''
        install -Dm644 ${./jar.png} $out/share/icons/hicolor/512x512/mimetypes/jar-file.png
      '')
      (pkgs.writeTextDir "share/mime/packages/jar-icon.xml" ''
        <?xml version="1.0" encoding="UTF-8"?>
        <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
          <mime-type type="application/java-archive">
            <icon name="jar-file"/>
          </mime-type>
        </mime-info>
      '')
    ];
  };
}
