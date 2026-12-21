{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.gaming.controllers;
in
{
  options.myConfig.gaming.controllers = {
    udevRules.enable = lib.mkEnableOption "udev rules for common game controllers (Steam Controller, DualSense, Switch Pro, ...)";
    xboxWireless.enable = lib.mkEnableOption "the xone driver (Xbox controllers over the wireless dongle)";
    xboxBluetooth.enable = lib.mkEnableOption "the xpadneo driver (Xbox controllers over Bluetooth)";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.udevRules.enable {
      hardware.steam-hardware.enable = true;
      services.udev.packages = [ pkgs.game-devices-udev-rules ];
    })
    (lib.mkIf cfg.xboxWireless.enable { hardware.xone.enable = true; })
    (lib.mkIf cfg.xboxBluetooth.enable { hardware.xpadneo.enable = true; })
  ];
}
