{ config, lib, ... }:
{
  options.myConfig.desktops.i3.enable = lib.mkEnableOption "i3 (X11)";

  config = lib.mkIf config.myConfig.desktops.i3.enable {
    services.xserver = {
      enable = true;
      windowManager.i3.enable = true;
    };
    xdg.portal.config.i3 = {
      default = [ "gtk" ];
      # Passwords for apps (gnome-keyring is on system-wide, see common/services.nix).
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };
  };
}
