{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.myConfig.apps.webBrowsers.brave.enable = lib.mkEnableOption "brave";

  config = lib.mkIf config.myConfig.apps.webBrowsers.brave.enable {
    environment.systemPackages = [ pkgs.brave ];
  };
}
