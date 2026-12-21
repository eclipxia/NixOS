{ lib, pkgs, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.myConfig.desktops.filemanagers.nautilus = {
    enable = lib.mkEnableOption "Nautilus (GNOME Files)";
    view = mkOption {
      type = types.enum [
        "icon-view"
        "list-view"
      ];
      default = "list-view";
      description = "Default folder view.";
    };
    sortDirectoriesFirst = mkOption {
      type = types.bool;
      default = true;
      description = "List folders before files (also in the GTK file chooser).";
    };
    archiveManager = mkOption {
      type = types.package;
      default = pkgs.file-roller;
      description = "Provides the right-click extract/compress entries.";
    };
  };
}
