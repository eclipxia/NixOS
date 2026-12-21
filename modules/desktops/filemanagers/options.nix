# Settings that apply to every file manager. Each manager's own options live
# in its subdirectory.
#
#   myConfig.desktops.filemanagers = {
#     default = "thunar";   # opens folders from browsers, xdg-open, ...
#     terminal = "kitty";   # "Open terminal here" everywhere
#     thunar.enable = true;
#     yazi.enable = true;
#   };
{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.filemanagers;
  inherit (lib) mkOption types;
  managers = [
    "thunar"
    "nautilus"
    "dolphin"
    "pcmanfm"
    "yazi"
  ];
in
{
  options.myConfig.desktops.filemanagers = {
    anyEnabled = mkOption {
      type = types.bool;
      readOnly = true;
      internal = true;
      default = lib.any (m: cfg.${m}.enable) managers;
      description = "True when any file manager is enabled.";
    };
    default = mkOption {
      type = types.nullOr (types.enum managers);
      default = null;
      description = "Manager that opens directories (xdg inode/directory). null leaves it unset.";
    };
    terminal = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "kitty";
      description = "Terminal used by each manager's \"Open terminal here\" action.";
    };
    showHidden = mkOption {
      type = types.bool;
      default = false;
      description = "Show dotfiles by default, where the manager supports a system-wide default (nautilus, pcmanfm, yazi).";
    };
    thumbnails = mkOption {
      type = types.bool;
      default = true;
      description = "Thumbnail support for video, PDF and office files.";
    };
    archives = mkOption {
      type = types.bool;
      default = true;
      description = "Archive tools (7z, unrar, zip) so extract/compress works everywhere.";
    };
    filesystems = mkOption {
      type = types.bool;
      default = true;
      description = "NTFS, exFAT and FAT tools so USB drives and Windows disks mount.";
    };
  };
}
