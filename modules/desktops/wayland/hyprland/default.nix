{ config, lib, ... }:
{
  options.myConfig.desktops.hyprland.enable = lib.mkEnableOption "hyprland (Wayland)";

  config = lib.mkIf config.myConfig.desktops.hyprland.enable {
    programs.hyprland.enable = true;
  };
}
