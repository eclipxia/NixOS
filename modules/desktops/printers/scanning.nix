{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.printers;
in
{
  config = lib.mkIf (cfg.enable && cfg.scanning.enable) {
    hardware.sane = {
      enable = true;
      extraBackends = cfg.scanning.backends;
    };
  };
}
