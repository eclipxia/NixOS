{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.printers;
in
{
  config = lib.mkIf cfg.enable {
    services.printing = {
      enable = true;
      inherit (cfg) drivers;
    };
  };
}
