{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.bluetooth;
in
{
  config = lib.mkIf cfg.enable {
    hardware.bluetooth = {
      enable = true;
      inherit (cfg) powerOnBoot;
      settings.General.Experimental = cfg.experimental;
    };
  };
}
