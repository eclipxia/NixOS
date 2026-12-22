{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.webBrowsers.brave;
in
{
  options.myConfig.apps.webBrowsers.brave = {
    enable = lib.mkEnableOption "brave";

    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "eimadpbcbfnmbkopoojfekhnkhdbieeh" ]; # Dark Reader
      description = ''
        Chrome Web Store extension IDs, installed and kept installed through
        Brave's managed policy (programs.chromium only writes Chromium's
        policy directory, so Brave gets its own). They install the next time
        Brave starts, and need network access.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.brave ];
    environment.etc."brave/policies/managed/extensions.json" = lib.mkIf (cfg.extensions != [ ]) {
      text = builtins.toJSON {
        ExtensionInstallForcelist = map (
          id: "${id};https://clients2.google.com/service/update2/crx"
        ) cfg.extensions;
      };
    };
  };
}
