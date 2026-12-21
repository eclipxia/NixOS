{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.myConfig.desktops.filemanagers.pcmanfm.enable {
    environment.systemPackages = with pkgs; [
      pcmanfm-qt
      lxqt.lxqt-archiver
      lxmenu-data # "Open with" application list
      shared-mime-info
    ];
    environment.pathsToLink = [ "/share/desktop-directories" ];
  };
}
