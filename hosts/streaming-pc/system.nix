# Boot loader, locale and the state version.
{ lib, ... }:
{
  myConfig.boot.loader = "systemd-boot";

  time.timeZone = lib.mkForce "America/Toronto";
  i18n.defaultLocale = lib.mkForce "en_CA.UTF-8";

  # The release it was first installed with; never bump it.
  system.stateVersion = "26.11";
}
