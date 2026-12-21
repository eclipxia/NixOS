{ config, lib, ... }:
{
  config = lib.mkIf config.myConfig.desktops.filemanagers.yazi.enable {
    programs.yazi.enable = true;
  };
}
