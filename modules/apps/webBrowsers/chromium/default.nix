{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myConfig.apps.webBrowsers.chromium.enable = lib.mkEnableOption "chromium";

  config = lib.mkIf config.myConfig.apps.webBrowsers.chromium.enable {
    environment.systemPackages = [ pkgs.chromium ];
  };
}
