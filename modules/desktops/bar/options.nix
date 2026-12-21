# Status bars. Style and modules live in your own dotfiles; these options only
# install the bar and wire it into the session.
{ lib, ... }:
{
  options.myConfig.desktops.bar = {
    waybar.enable = lib.mkEnableOption "Waybar (Wayland: hyprland, niri, sway)";
    polybar.enable = lib.mkEnableOption "Polybar (X11: i3)";
  };
}
