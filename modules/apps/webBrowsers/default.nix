# Firefox is imported from modules/nixos: nix-darwin has no programs.firefox.
{ ... }:
{
  imports = [
    ./brave
    ./chromium
  ];
}
