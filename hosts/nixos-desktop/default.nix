# The desktop PC. Laid out like hosts/template-linux.
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ./drives.nix
    ./system.nix
    ./kernel.nix
    ./graphics.nix
    ./gaming.nix
    ./shell.nix
    ./dev.nix
    ./social.nix
    ./desktop.nix
    ./apps.nix
    ./services.nix
    ./security.nix
    ./cloud.nix
    ./virtualisation.nix
  ];
}
