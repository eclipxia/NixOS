{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.apps.webBrowsers.firefox;
in
{
  options.myConfig.apps.webBrowsers.firefox = {
    enable = lib.mkEnableOption "firefox";

    extensions = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = lib.literalExpression ''{ ublock-origin = "uBlock0@raymondhill.net"; }'';
      description = ''
        Extensions installed and kept installed through Firefox policies.
        The name is the addons.mozilla.org slug (the last part of the add-on's
        URL), the value is the add-on ID (its guid). They install the next
        time Firefox starts, and need network access.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    programs.firefox = {
      enable = true;
      policies.ExtensionSettings = lib.mapAttrs' (slug: id: {
        name = id;
        value = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
          installation_mode = "force_installed";
        };
      }) cfg.extensions;
    };
  };
}
