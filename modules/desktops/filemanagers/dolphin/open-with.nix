# Dolphin finds apps for "Open with" through the Plasma application menu.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops.filemanagers.dolphin;
in
{
  config = lib.mkIf (cfg.enable && cfg.openWithMenu) {
    environment.sessionVariables.XDG_MENU_PREFIX = "plasma-";
    environment.etc."xdg/menus/plasma-applications.menu".source =
      "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
  };
}
