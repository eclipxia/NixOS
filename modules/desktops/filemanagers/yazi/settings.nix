{ config, lib, ... }:
let
  fm = config.myConfig.desktops.filemanagers;
  cfg = fm.yazi;
in
{
  config = lib.mkIf cfg.enable {
    programs.yazi.settings = {
      yazi = lib.mkMerge [
        {
          mgr = {
            show_hidden = fm.showHidden;
            sort_by = cfg.sortBy;
            sort_dir_first = true;
            linemode = "size";
            show_symlink = true;
          };
          # Text opens in $EDITOR, everything else through xdg-open.
          opener = {
            edit = [
              {
                run = ''$EDITOR "$@"'';
                block = true;
                desc = "Edit";
                for = "unix";
              }
            ];
            open = [
              {
                run = ''xdg-open "$@"'';
                orphan = true;
                desc = "Open";
                for = "linux";
              }
            ];
            extract = [
              {
                run = ''7z x "$1"'';
                desc = "Extract here";
                for = "unix";
              }
            ];
          };
        }
        cfg.settings
      ];
      inherit (cfg) keymap theme;
    };
  };
}
