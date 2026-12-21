{ config, lib, ... }:
{
  options.myConfig.gaming.gamescope.enable =
    lib.mkEnableOption "gamescope (micro-compositor: upscaling, frame limiting, HDR; `gamescope -- %command%`)";

  config = lib.mkIf config.myConfig.gaming.gamescope.enable {
    programs.gamescope = {
      enable = true;
      capSysNice = true;
    };
  };
}
