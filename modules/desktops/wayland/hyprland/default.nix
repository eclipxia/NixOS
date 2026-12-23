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
    xdg.portal.config.hyprland = {
      default = [
        "hyprland"
        "gtk"
      ];
      # Passwords for apps (gnome-keyring is on system-wide, see common/services.nix).
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };
    environment.systemPackages = [ pkgs.hyprpicker ];
  };
}
