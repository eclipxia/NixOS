# One cursor theme for every desktop: Wayland, XWayland, GTK and the shipped
# niri config.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops.cursor;
in
{
  options.myConfig.desktops.cursor = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Set the cursor theme below on any desktop.";
    };
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.apple-cursor;
      defaultText = lib.literalExpression "pkgs.apple-cursor";
      example = lib.literalExpression "pkgs.bibata-cursors";
      description = "Package providing the theme.";
    };
    theme = lib.mkOption {
      type = lib.types.str;
      default = "macOS";
      example = "Bibata-Modern-Classic";
      description = "Theme directory name under the package's share/icons.";
    };
    size = lib.mkOption {
      type = lib.types.ints.positive;
      default = 24;
      description = "Cursor size in pixels.";
    };
  };

  config = lib.mkIf (config.myConfig.desktops.anyEnabled && cfg.enable) {
    environment = {
      systemPackages = [ cfg.package ];
      sessionVariables = {
        XCURSOR_THEME = cfg.theme;
        XCURSOR_SIZE = toString cfg.size;
      };
    };
    xdg.icons.fallbackCursorThemes = [ cfg.theme ];

    programs.dconf.profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          cursor-theme = cfg.theme;
          cursor-size = lib.gvariant.mkInt32 cfg.size;
        };
      }
    ];
  };
}
