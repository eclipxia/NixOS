{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.printers;
in
{
  config = lib.mkIf (cfg.enable && cfg.discovery) {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
  };
}
