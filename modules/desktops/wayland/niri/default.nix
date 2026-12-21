{ config, lib, ... }:
{
  options.myConfig.desktops.niri.enable = lib.mkEnableOption "niri (Wayland)";

  config = lib.mkIf config.myConfig.desktops.niri.enable {
    # The niri module already wires xdg-desktop-portal-gnome (screencast via
    # PipeWire) and the GTK portal, plus xwayland-satellite.
    programs.niri.enable = true;
  };
}
