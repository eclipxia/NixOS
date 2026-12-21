{ config, lib, ... }:
let
  cfg = config.myConfig.desktops.audio;
in
{
  config = lib.mkIf cfg.enable {
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa = {
        enable = true;
        inherit (cfg) support32Bit;
      };
      pulse.enable = true;
      wireplumber.enable = true;
    };
  };
}
