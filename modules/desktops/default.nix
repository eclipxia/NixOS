# NixOS only. Imported from modules/nixos.
{ ... }:
{
  imports = [
    ./common
    ./audio
    ./bar
    ./bluetooth
    ./filemanagers
    ./printers
    ./wayland/hyprland
    ./wayland/niri
    ./wayland/sway
    ./x11
  ];
}
