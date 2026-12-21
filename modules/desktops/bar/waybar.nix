{ config, lib, ... }:
{
  config = lib.mkIf config.myConfig.desktops.bar.waybar.enable {
    programs.waybar.enable = true;
  };
}
