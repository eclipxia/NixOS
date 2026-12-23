{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myConfig.desktops.sway.enable = lib.mkEnableOption "sway (Wayland)";

  config = lib.mkIf config.myConfig.desktops.sway.enable {
    programs.sway = {
      enable = true;
      wrapperFeatures.gtk = true;
      xwayland.enable = true;
    };
    # wlroots portal for screencast/screenshot; the sway module itself sets
    # the GTK fallback for file pickers.
    xdg.portal.wlr.enable = true;
    # Passwords for apps (gnome-keyring is on system-wide, see common/services.nix).
    xdg.portal.config.sway."org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    environment.systemPackages = [ pkgs.swaylock ];
  };
}
