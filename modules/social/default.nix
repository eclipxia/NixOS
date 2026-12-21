# NixOS only. Imported from modules/nixos. Everything is off until a host
# enables it, e.g. myConfig.social.signal.enable = true;
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.social;
in
{
  options.myConfig.social = {
    signal.enable = lib.mkEnableOption "Signal";
    telegram.enable = lib.mkEnableOption "Telegram";
    vesktop.enable = lib.mkEnableOption "Vesktop (Discord client with Vencord, Wayland screen sharing with audio)";
    equibop.enable = lib.mkEnableOption "Equibop (Discord client with Equicord)";
  };

  config.environment.systemPackages =
    lib.optional cfg.signal.enable pkgs.signal-desktop
    ++ lib.optional cfg.telegram.enable pkgs.telegram-desktop
    ++ lib.optional cfg.vesktop.enable pkgs.vesktop
    ++ lib.optional cfg.equibop.enable pkgs.equibop;
}
