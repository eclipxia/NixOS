# System-wide defaults (users override in ~/.config/pcmanfm-qt).
{ config, lib, ... }:
let
  fm = config.myConfig.desktops.filemanagers;
in
{
  config = lib.mkIf fm.pcmanfm.enable {
    environment.etc."xdg/pcmanfm-qt/default/settings.conf".text = lib.generators.toINI { } {
      Behavior = {
        SingleClick = false;
        UseTrash = true;
        ConfirmDelete = true;
        NoUsbTrash = true;
      };
      FolderView = {
        ShowHidden = fm.showHidden;
        Mode = "detailed";
        SortFolderFirst = true;
      };
      Thumbnail.ShowThumbnails = fm.thumbnails;
    };
    environment.etc."xdg/libfm/libfm.conf" = lib.mkIf (fm.terminal != null) {
      text = lib.generators.toINI { } { config.terminal = fm.terminal; };
    };
  };
}
