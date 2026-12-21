{ lib, pkgs, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.myConfig.desktops.filemanagers.thunar = {
    enable = lib.mkEnableOption "Thunar";
    plugins = mkOption {
      type = types.listOf types.package;
      default = with pkgs; [
        thunar-archive-plugin
        thunar-volman
        thunar-media-tags-plugin
      ];
      description = "Thunar plugins.";
    };
    archiveManager = mkOption {
      type = types.package;
      default = pkgs.file-roller;
      description = "Used by the archive plugin for extract/compress.";
    };
    customActions = mkOption {
      type = types.listOf types.attrs;
      default = [ ];
      example = lib.literalExpression ''[ { name = "Edit"; description = "Open in nvim"; command = "nvim %f"; } ]'';
      description = "Extra right-click actions: name, description, command, and optionally patterns, directories, all.";
    };
  };
}
