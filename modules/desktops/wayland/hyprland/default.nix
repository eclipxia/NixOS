{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myConfig.desktops.hyprland.enable = lib.mkEnableOption "Hyprland (Wayland)";

  config = lib.mkIf config.myConfig.desktops.hyprland.enable {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
      # The module adds xdg-desktop-portal-hyprland (screencast, screenshot).
    };
    # File picker etc. from GTK, the rest from Hyprland's backend.
    xdg.portal.config.hyprland.default = [
      "hyprland"
      "gtk"
    ];
    environment.systemPackages = [ pkgs.hyprpicker ];
  };
}
