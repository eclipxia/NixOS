# Shared by NixOS and nix-darwin.
{ config, lib, pkgs, ... }:
{
  imports = [
    ../apps
    ../shell
    ../dev
    ../cloud
    ../services
    ../user
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings = lib.mkIf config.nix.enable {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    warn-dirty = false;
  };

  environment.systemPackages = with pkgs; [
    statix
    deadnix
    git
    vim
    curl
    nil
    nixfmt
  ];
}
