# The MacBook (nix-darwin). Laid out like hosts/nixos-desktop.
{
  imports = [
    ./apps.nix
    ./shell.nix
    ./dev.nix
  ];
}
