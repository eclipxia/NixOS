# Boot loader, locale, user groups and the state version.
{ lib, username, ... }:
{
  # UEFI + systemd-boot. For BIOS/GRUB:
  #   boot.loader.grub = { enable = true; device = "/dev/sda"; };
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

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
