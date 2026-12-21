{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myConfig.desktops.audio;
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages =
      lib.optional cfg.controlPanel pkgs.pavucontrol
      # JACK clients run through the pw-jack wrapper (no global LD_LIBRARY_PATH).
      ++ lib.optional cfg.jack.enable pkgs.pipewire.jack;
  };
}
