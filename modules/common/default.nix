# Shared by NixOS and nix-darwin.
{ pkgs, ... }:
{
  imports = [
    ../apps
    ../shell
    ../dev
  ];

  nixpkgs.config.allowUnfree = true;

  nix.settings = {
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
