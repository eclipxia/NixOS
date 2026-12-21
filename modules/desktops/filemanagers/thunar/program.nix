{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.filemanagers.thunar;
in
{
  config = lib.mkIf cfg.enable {
    programs.thunar = {
      enable = true;
      inherit (cfg) plugins;
    };
    programs.xfconf.enable = true; # lets Thunar persist its settings
    environment.systemPackages = [ cfg.archiveManager ];
  };
}
