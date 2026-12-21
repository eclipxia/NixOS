{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.bluetooth;
in
{
  config = lib.mkIf (cfg.enable && cfg.gui) {
    services.blueman.enable = true;
  };
}
