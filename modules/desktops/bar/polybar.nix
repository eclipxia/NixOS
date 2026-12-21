{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.myConfig.desktops.bar.polybar.enable {
    environment.systemPackages = [ pkgs.polybar ];
  };
}
