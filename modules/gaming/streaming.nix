{ config, lib, ... }:
let
  cfg = config.myConfig.gaming.streaming.sunshine;
in
{
  options.myConfig.gaming.streaming.sunshine.enable =
    lib.mkEnableOption "Sunshine (stream games to Moonlight clients on the local network)";

  config = lib.mkIf cfg.enable {
    services.sunshine = {
      enable = true;
      autoStart = true;
      capSysAdmin = true; # needed for KMS screen capture
      openFirewall = false; # opened below, LAN only
    };

    myConfig.security.firewall.rules.sunshine = {
      tcp = [
        47984
        47989
        47990
        48010
      ];
      udp = [
        47998
        47999
        48000
        48002
      ];
      from = config.myConfig.gaming.lanSources;
    };
  };
}
