# NixOS only. Imported from modules/nixos.
{ ... }:
{
  imports = [
    ./amd
    ./intel
    ./nvidia
  ];
}
