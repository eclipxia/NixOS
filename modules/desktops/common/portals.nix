# xdg-desktop-portal: screencast, screenshot, file pickers, "open with".
# Each window manager adds its own backend (see wayland/*, x11/*).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops;
in
{
  config = lib.mkIf cfg.anyEnabled {
    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ] ++ cfg.portals.extraPortals;
    };
  };
}
