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
    ./wayland/oxwc
    ./wayland/sway
    ./x11
  ];
}
