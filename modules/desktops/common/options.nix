# Options shared by every desktop. `anyEnabled` / `anyWayland` are read-only
# flags the other desktop modules key off.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops;
  inherit (lib) mkOption types;
  wayland = [
    "hyprland"
    "niri"
    "oxwc"
    "sway"
  ];
  anyWayland = lib.any (n: cfg.${n}.enable) wayland;
in
{
  options.myConfig.desktops = {
    anyEnabled = mkOption {
      type = types.bool;
      readOnly = true;
      internal = true;
      default = anyWayland || cfg.i3.enable;
      description = "True when any window manager is enabled.";
    };
    anyWayland = mkOption {
      type = types.bool;
      readOnly = true;
      internal = true;
      default = anyWayland;
      description = "True when any Wayland window manager is enabled.";
    };
    displayManager = mkOption {
      type = types.enum [
        "none"
        "greetd"
        "sddm"
      ];
      default = "greetd";
      description = "Login manager. greetd runs tuigreet and lists every enabled session; none = start from a TTY.";
    };
    fonts.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Noto, emoji and JetBrains Mono Nerd Font.";
    };
    extraPackages = mkOption {
      type = types.listOf types.package;
      default = with pkgs; [
        wl-clipboard
        grim
        slurp
        brightnessctl
        playerctl
        xdg-utils
        xdg-user-dirs
      ];
      description = "Desktop utilities installed with any desktop. Replaces the defaults when set.";
    };
    portals.extraPortals = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Additional xdg-desktop-portal backends.";
    };
  };
}
