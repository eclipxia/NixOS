{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.webBrowsers.chromium;
in
{
  options.myConfig.apps.webBrowsers.chromium = {
    enable = lib.mkEnableOption "chromium";

    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "ddkjiahejlhfcafbddmgiahcphecmpfh" ]; # uBlock Origin Lite
      description = ''
        Chrome Web Store extension IDs (the long id at the end of a store URL),
        installed and kept installed through Chromium's managed policy. They
        install the next time Chromium starts, and need network access.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.chromium ];
    # Not programs.chromium: it also writes the same policy for Brave.
    environment.etc."chromium/policies/managed/extensions.json" = lib.mkIf (cfg.extensions != [ ]) {
      text = builtins.toJSON {
        ExtensionInstallForcelist = map (
          id: "${id};https://clients2.google.com/service/update2/crx"
        ) cfg.extensions;
      };
    };
  };
}
