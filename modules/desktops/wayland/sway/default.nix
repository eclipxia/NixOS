{ config, lib, ... }:
{
  options.myConfig.desktops.sway.enable = lib.mkEnableOption "sway (Wayland)";

  config = lib.mkIf config.myConfig.desktops.sway.enable {
    programs.sway.enable = true;
  };
}
