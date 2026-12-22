{ lib, username, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./apps.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # modules/nixos sets defaults for both.
  time.timeZone = lib.mkForce "America/Toronto";
  i18n.defaultLocale = lib.mkForce "en_CA.UTF-8";

  myConfig = {
    desktops = {
      niri.enable = true; # ships the config, Quickshell bar and its tools
      bluetooth.enable = true;
      printers = {
        enable = true;
        scanning.enable = true;
      };
      filemanagers = {
        default = "dolphin";
        terminal = "kitty";
        dolphin.enable = true;
      };
    };

    shell = {
      defaultShell = "zsh";
      zsh = {
        enable = true;
        fzg.enable = true;
        tools.enable = true;
      };
    };

    security.firewall.enable = true;

    # The GPU driver is hardware setup and still to be chosen, e.g.
    # graphics.nvidia.enable = true;
  };

  users.users.${username}.extraGroups = [
    "docker" # root-equivalent
    "libvirtd"
  ];

  system.stateVersion = "26.11"; # set once at install, never bump
}
