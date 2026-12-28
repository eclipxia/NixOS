# Linux-only services; imported from modules/nixos.
#   myConfig.services.docker.enable = true;
{ config, lib, ... }:
let
  cfg = config.myConfig.services;
in
{
  options.myConfig.services = {
    docker.enable = lib.mkEnableOption "the Docker daemon";
    kdeconnect.enable = lib.mkEnableOption "KDE Connect (opens its firewall ports)";
    openrgb.enable = lib.mkEnableOption "the OpenRGB server for RGB lighting";
  };

  config = {
    virtualisation.docker.enable = lib.mkIf cfg.docker.enable true;
    programs.kdeconnect.enable = lib.mkIf cfg.kdeconnect.enable true;
    services.hardware.openrgb.enable = lib.mkIf cfg.openrgb.enable true;
  };
}
