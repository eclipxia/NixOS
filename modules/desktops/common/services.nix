# Session plumbing most desktop apps assume exists.
{ config, lib, ... }:
{
  config = lib.mkIf config.myConfig.desktops.anyEnabled {
    services = {
      dbus.enable = true;
      gnome.gnome-keyring.enable = true;
      upower.enable = true;
    };
    programs.dconf.enable = true;
  };
}
