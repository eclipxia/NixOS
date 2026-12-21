{ config, lib, ... }:
{
  config = lib.mkIf config.myConfig.desktops.anyEnabled {
    qt = {
      enable = true;
      platformTheme = "gnome";
      style = "adwaita-dark";
    };
  };
}
