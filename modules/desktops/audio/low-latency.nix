{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.audio;
in
{
  config = lib.mkIf (cfg.enable && cfg.lowLatency) {
    services.pipewire.extraConfig.pipewire."92-low-latency"."context.properties" = {
      "default.clock.rate" = 48000;
      "default.clock.quantum" = 64;
      "default.clock.min-quantum" = 32;
      "default.clock.max-quantum" = 256;
    };
  };
}
