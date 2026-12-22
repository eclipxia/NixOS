# Boot loader, locale, user groups and the state version.
{ lib, username, ... }:
{
  myConfig.boot = {
    loader = "grub"; # systemd-boot | grub | limine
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

  # modules/nixos sets defaults for both.
  time.timeZone = lib.mkForce "America/Toronto";
  i18n.defaultLocale = lib.mkForce "en_CA.UTF-8";

  users.users.${username} = {
    # Temporary, for the first login only: change it with `passwd`, then delete
    # this line. It applies when the user is created, never over a later password.
    initialPassword = "Password1";
    extraGroups = [
      "docker" # root-equivalent
      "libvirtd"
    ];
  };

  # Set once to the release you install, never bump it afterwards.
  system.stateVersion = "26.11";
}
