# Boot loader, locale and the state version.
{ lib, ... }:
{
  myConfig.boot = {
    loader = "systemd-boot"; # systemd-boot | grub | limine
    # biosDevice = "/dev/sda"; # legacy BIOS machines (grub or limine)
    # configurationLimit = 10; # generations kept in the menu
    timeout = 5;
    osProber = false; # grub only: list Windows and other systems
  };

  # modules/nixos sets UTC; override per machine.
  time.timeZone = lib.mkForce "UTC"; # TODO e.g. "Europe/Paris"

  # Set once to the release you install, never bump it afterwards.
  system.stateVersion = "26.11";
}
