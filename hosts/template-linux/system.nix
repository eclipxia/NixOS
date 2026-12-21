# Boot loader, locale and the state version.
{ lib, ... }:
{
  # UEFI + systemd-boot. For BIOS/GRUB:
  #   boot.loader.grub = { enable = true; device = "/dev/sda"; };
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # modules/nixos sets UTC; override per machine.
  time.timeZone = lib.mkForce "UTC"; # TODO e.g. "Europe/Paris"

  # Set once to the release you install, never bump it afterwards.
  system.stateVersion = "26.11";
}
