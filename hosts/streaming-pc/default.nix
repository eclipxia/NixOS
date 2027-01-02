# A couch PC for watching things in a browser, driven by an Xbox controller.
# See README.md.
{
  imports = [
    ./hardware-configuration.nix
    ./system.nix
    ./kernel.nix
    ./gaming.nix
    ./desktop.nix
    ./apps.nix
    ./security.nix
    ./controller.nix
  ];
}
