# Pick window managers; portals, audio, polkit and the login manager follow.
{ pkgs, ... }:
{
  myConfig.desktops = {
    niri.enable = true; # the niri-config flake's config.kdl and the Quickshell bar
    niri.wallpaper = "/home/eclipxia/Pictures/wallpapers/Hospital.png";

    oxwc.enable = true; # second session to pick at login; config in modules/desktops/wayland/oxwc

    kitty.enable = true; # JetBrainsMono Nerd Font, Dracula colors on a black background
    theme.monochrome.enable = true; # dark grey GTK + Qt
    cursor.package = pkgs.capitaine-cursors;
    cursor.theme = "capitaine-cursors"; # or "capitaine-cursors-white"
    bluetooth.enable = true;

    printers = {
      enable = true;
      scanning.enable = true;
    };

    filemanagers = {
      default = "dolphin"; # "thunar" | "nautilus" | "dolphin" | "pcmanfm" | "yazi"
      terminal = "kitty"; # used by "Open terminal here"
      dolphin.enable = true;
    };
  };
}
