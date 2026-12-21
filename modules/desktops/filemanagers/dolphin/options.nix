{ lib, ... }:
{
  options.myConfig.desktops.filemanagers.dolphin = {
    enable = lib.mkEnableOption "Dolphin (KDE)";
    openWithMenu = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Make the "Open with" menu list your apps outside Plasma. Needs the
        Plasma application menu, so this pulls in plasma-workspace (large).
      '';
    };
  };
}
