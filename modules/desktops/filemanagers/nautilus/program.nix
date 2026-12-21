{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops.filemanagers.nautilus;
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.nautilus
      cfg.archiveManager
      pkgs.adwaita-icon-theme
    ];
  };
}
