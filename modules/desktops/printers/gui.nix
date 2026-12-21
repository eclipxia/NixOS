{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.printers;
in
{
  config = lib.mkIf (cfg.enable && cfg.gui) {
    programs.system-config-printer.enable = true;
  };
}
