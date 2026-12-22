# kitty's system-wide config: JetBrainsMono Nerd Font and Dracula colors on a
# black background. kitty looks in $XDG_CONFIG_DIRS (which has /etc/xdg) when
# there is no ~/.config/kitty/kitty.conf, so a user config still wins.
{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.kitty;
in
{
  options.myConfig.desktops.kitty = {
    enable = lib.mkEnableOption "the shipped kitty config (font and colors) as /etc/xdg/kitty/kitty.conf";

    config = lib.mkOption {
      type = lib.types.path;
      default = ./kitty.conf;
      description = "File installed as the system-wide kitty config. The default is modules/desktops/common/kitty.conf.";
    };
  };

  config = lib.mkIf (config.myConfig.desktops.anyEnabled && cfg.enable) {
    environment.etc."xdg/kitty/kitty.conf".source = cfg.config;
  };
}
