# NixOS only. Imported from modules/nixos.
{ ... }:
{
  imports = [
    ./common
    ./wayland/hyprland
    ./wayland/niri
    ./wayland/sway
    ./x11
  ];
}
