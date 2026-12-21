{ config, lib, ... }:
{
  options.myConfig.desktops.niri.enable = lib.mkEnableOption "niri (Wayland)";

  config = lib.mkIf config.myConfig.desktops.niri.enable {
    programs.niri.enable = true;
  };
}
