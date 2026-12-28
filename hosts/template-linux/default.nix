# Template for an x86_64 Linux machine. Copy this directory, see README.md.
# Every feature below is present but switched off, so this evaluates as-is and
# a typo in an option name fails the build instead of being ignored.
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
    ./services.nix
    ./security.nix
    ./cloud.nix
    ./virtualisation.nix
  ];
}
