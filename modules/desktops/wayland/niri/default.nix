# niri. The config and everything it needs live in the niri-config flake input;
# this maps the repo's options onto that module.
{
  config,
  inputs,
  lib,
  username,
  ...
}:
let
  cfg = config.myConfig.desktops.niri;
  shippedConfig = "${inputs.niri-config}/config.kdl";
  shipped = toString cfg.configFile == shippedConfig;

  inherit (config.myConfig.desktops) cursor;
in
{
  imports = [ inputs.niri-config.nixosModules.default ];

  options.myConfig.desktops.niri = {
    enable = lib.mkEnableOption "niri (Wayland)";

    configFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = shippedConfig;
      description = ''
        System-wide niri config. The default is config.kdl from the niri-config flake input,
        which also installs the tools it calls and turns on the Quickshell bar;
        null leaves niri on its built-in default.
      '';
    };

    wallpaper = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = if shipped then "/home/${username}/Pictures/image.png" else null;
      defaultText = lib.literalMD "`~/Pictures/image.png` with the shipped config, otherwise null";
      example = lib.literalExpression "./wallpaper.png";
      description = ''
        Image swaybg shows, scaled to fill every screen. A Nix path (./wallpaper.png)
        is copied into the store; an absolute path in quotes is read from disk
        at login. null sets no wallpaper. Needs configFile.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    programs.niri-config = {
      enable = true;
      inherit (cfg) configFile wallpaper;
      cursor = lib.mkIf cursor.enable { inherit (cursor) theme size; };
    };

    # The shipped config expects the bar.
    myConfig.desktops.bar.quickshell.enable = lib.mkIf shipped (lib.mkDefault true);
  };
}
