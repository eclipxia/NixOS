# The desktop PC. Laid out like hosts/template-linux.
{
  imports = [
    ./hardware-configuration.nix
    ./system.nix
    ./kernel.nix
    ./graphics.nix
    ./gaming.nix
    ./shell.nix
    ./dev.nix
    ./social.nix
    ./desktop.nix
    ./apps.nix
    ./security.nix
  ];
}
