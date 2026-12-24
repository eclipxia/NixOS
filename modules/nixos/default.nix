# NixOS-only settings shared by every Linux host.
{ username, pkgs, ... }:
{
  imports = [
    ../cloud/linux.nix
    ../boot
    ../desktops
    ../graphics
    ../gaming
    ../social
    ../virtualisation
    ../security
    ../kernel
    ../apps/obs
    ../apps/webBrowsers/firefox
  ];

  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;

  networking.networkmanager.enable = true;
  time.timeZone = "UTC"; # TODO: set yours
  i18n.defaultLocale = "en_US.UTF-8";

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings.auto-optimise-store = true;
}
