# NixOS only. Imported from modules/nixos.
{ ... }:
{
  imports = [
    ./wayland/hyprland
    ./wayland/niri
    ./wayland/sway
    ./x11
  ];
}
