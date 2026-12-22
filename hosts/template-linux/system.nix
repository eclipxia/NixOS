# Boot loader, locale and the state version.
{ lib, ... }:
{
  myConfig.boot = {
    loader = "systemd-boot"; # systemd-boot | grub | limine
    # biosDevice = "/dev/sda"; # legacy BIOS machines (grub or limine)
    # configurationLimit = 10; # generations kept in the menu
    timeout = 5;
    osProber = false; # grub only: list Windows and other systems
    memtest = false;
    systemdBoot = {
      consoleMode = "keep"; # "max" for the highest resolution
      editor = true; # false stops kernel parameters being edited at boot
    };
    grub = {
      # theme = "${pkgs.sleek-grub-theme}"; # needs { pkgs, ... }: at the top
      # background = ./boot.png;
      resolution = "auto";
      rememberLast = false;
      extraEntries = "";
    };
  };

  # modules/nixos sets UTC; override per machine.
  time.timeZone = lib.mkForce "UTC"; # TODO e.g. "Europe/Paris"

  # Set once to the release you install, never bump it afterwards.
  system.stateVersion = "26.11";
}
