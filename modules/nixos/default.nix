# NixOS-only settings shared by every Linux host.
{
  inputs,
  username,
  pkgs,
  ...
}:
{
  imports = [
    ../cloud/linux.nix
    ../services/linux.nix
    ../services/custom.nix
    ../boot
    ../desktops
    ../graphics
    ../gaming
    ../social
    inputs.virt-nix.nixosModules.default
    inputs.fzg.nixosModules.default
    ../security
    ../kernel
    ../apps/obs
    ../apps/davinci-resolve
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

  # 4.22.0 fails nixpkgs' metadata check, which looks the package up as
  # "proton-vpn". Drop this once unstable builds it. Linux only: the macOS
  # package is a prebuilt app.
  nixpkgs.overlays = [
    (_: prev: {
      proton-vpn = prev.proton-vpn.overrideAttrs { dontCheckPythonMetadata = true; };
    })
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings.auto-optimise-store = true;
}
