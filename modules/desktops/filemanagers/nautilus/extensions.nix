# Quick-look, search/indexing and "Open in terminal".
{ config, lib, ... }:
let
  fm = config.myConfig.desktops.filemanagers;
in
{
  config = lib.mkIf fm.nautilus.enable {
    services.gnome.sushi.enable = true; # spacebar preview
    services.gnome.localsearch.enable = true;
    services.gnome.tinysparql.enable = true;
    programs.nautilus-open-any-terminal = lib.mkIf (fm.terminal != null) {
      enable = true;
      inherit (fm) terminal;
    };
  };
}
