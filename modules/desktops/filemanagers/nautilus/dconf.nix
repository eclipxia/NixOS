# System-wide defaults through a dconf profile; users can still change them.
{ config, lib, ... }:
let
  fm = config.myConfig.desktops.filemanagers;
  cfg = fm.nautilus;
  chooser = {
    show-hidden = fm.showHidden;
    sort-directories-first = cfg.sortDirectoriesFirst;
  };
in
{
  config = lib.mkIf cfg.enable {
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/gnome/nautilus/preferences" = {
            default-folder-viewer = cfg.view;
            show-hidden-files = fm.showHidden;
            default-sort-order = "name";
          };
          "org/gtk/gtk4/settings/file-chooser" = chooser;
          "org/gtk/settings/file-chooser" = chooser;
        };
      }
    ];
  };
}
