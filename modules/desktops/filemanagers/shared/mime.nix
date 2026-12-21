{ config, lib, ... }:
let
  fm = config.myConfig.desktops.filemanagers;
  desktopFile = {
    thunar = "thunar.desktop";
    nautilus = "org.gnome.Nautilus.desktop";
    dolphin = "org.kde.dolphin.desktop";
    pcmanfm = "pcmanfm-qt.desktop";
    yazi = "yazi.desktop";
  };
in
{
  config = lib.mkIf (fm.default != null) {
    xdg.mime.defaultApplications."inode/directory" = desktopFile.${fm.default};
  };
}
