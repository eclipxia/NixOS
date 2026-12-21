{ config, lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.myConfig.desktops.audio = {
    enable = mkOption {
      type = types.bool;
      default = config.myConfig.desktops.anyEnabled;
      defaultText = "true when any desktop is enabled";
      description = "PipeWire with WirePlumber, ALSA and PulseAudio compatibility.";
    };
    jack.enable = lib.mkEnableOption "JACK compatibility through the pw-jack wrapper (pro-audio tools)";
    support32Bit = mkOption {
      type = types.bool;
      default = true;
      description = "32-bit ALSA support (Steam, Wine).";
    };
    lowLatency = lib.mkEnableOption "a smaller PipeWire quantum for lower latency";
    controlPanel = mkOption {
      type = types.bool;
      default = true;
      description = "Install pavucontrol.";
    };
  };
}
