# Boot loader, locale, user groups and the state version.
{ lib, username, ... }:
{
  myConfig.boot = {
    loader = "systemd-boot"; # systemd-boot | grub | limine
    # biosDevice = "/dev/sda"; # legacy BIOS machines (grub or limine)
    # configurationLimit = 10; # generations kept in the menu
    timeout = 5;
    osProber = false; # grub only: list Windows and other systems
  };

  # modules/nixos sets defaults for both.
  time.timeZone = lib.mkForce "America/Toronto";
  i18n.defaultLocale = lib.mkForce "en_CA.UTF-8";

  users.users.${username}.extraGroups = [
    "docker" # root-equivalent
    "libvirtd"
  ];

  # Set once to the release you install, never bump it afterwards.
  system.stateVersion = "26.11";
}
