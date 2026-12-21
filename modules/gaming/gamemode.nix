{ config, lib, ... }:
{
  options.myConfig.gaming.gamemode.enable =
    lib.mkEnableOption "GameMode (CPU governor and scheduling boost while a game runs; launch with `gamemoderun %command%`)";

  config = lib.mkIf config.myConfig.gaming.gamemode.enable {
    programs.gamemode = {
      enable = true;
      enableRenice = true;
    };
  };
}
