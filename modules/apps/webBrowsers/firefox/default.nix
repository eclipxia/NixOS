{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myConfig.apps.webBrowsers.firefox.enable = lib.mkEnableOption "firefox";

  config = lib.mkIf config.myConfig.apps.webBrowsers.firefox.enable {
    environment.systemPackages = [ pkgs.firefox ];
  };
}
