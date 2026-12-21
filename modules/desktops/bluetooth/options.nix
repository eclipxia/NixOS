{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.myConfig.desktops.bluetooth = {
    enable = lib.mkEnableOption "Bluetooth (BlueZ)";
    powerOnBoot = mkOption {
      type = types.bool;
      default = true;
      description = "Power the adapter on at boot.";
    };
    gui = mkOption {
      type = types.bool;
      default = true;
      description = "Run the Blueman manager and tray applet.";
    };
    experimental = mkOption {
      type = types.bool;
      default = false;
      description = "BlueZ experimental features (battery level reporting for some devices).";
    };
  };
}
