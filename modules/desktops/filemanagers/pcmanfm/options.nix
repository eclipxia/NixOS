{ lib, ... }:
{
  options.myConfig.desktops.filemanagers.pcmanfm.enable =
    lib.mkEnableOption "PCManFM-Qt (lightweight)";
}
